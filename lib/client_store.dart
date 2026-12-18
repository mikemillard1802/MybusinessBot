import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Saves each client's interview answers, bot team and bot memory as JSON
/// files on this computer (outside the Git repo, so nothing private is pushed).
///
/// Layout:  <app data>/BizBot/active.json
///          <app data>/BizBot/clients/<client-id>/profile.json  (interview answers)
///          <app data>/BizBot/clients/<client-id>/team.json     (bot roles + gates)
///          <app data>/BizBot/clients/<client-id>/memory.json   (what the bots remember)
class ClientSummary {
  final String id, name, type, updated;
  ClientSummary(this.id, this.name, this.type, this.updated);
}

class ClientStore {
  final Directory root;
  ClientStore(this.root);

  static Future<ClientStore> open() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/BizBot');
    await dir.create(recursive: true);
    return ClientStore(dir);
  }

  static String slug(String name) {
    final s = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return s.isEmpty ? 'client' : s;
  }

  Directory _dir(String id) => Directory('${root.path}/clients/$id');
  File _file(String id, String name) => File('${_dir(id).path}/$name');
  File get _activeFile => File('${root.path}/active.json');

  Future<void> _write(File f, Object data) async {
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(const JsonEncoder.withIndent('  ').convert(data),
        flush: true);
    if (await f.exists()) await f.delete();
    await tmp.rename(f.path);
  }

  Future<Map<String, dynamic>?> _read(File f) async {
    if (!await f.exists()) return null;
    try {
      return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Called when the interview finishes. Creates or updates the client and
  /// keeps any earlier notes and event history.
  Future<String> saveInterview({
    required Map<String, Object> answers,
    required List<Map<String, Object>> team,
  }) async {
    final id = slug((answers['name'] ?? 'client').toString());
    final now = DateTime.now().toIso8601String();
    final old = await _read(_file(id, 'profile.json'));

    await _write(_file(id, 'profile.json'), {
      'id': id,
      'createdAt': old?['createdAt'] ?? now,
      'updatedAt': now,
      'answers': answers,
    });
    await _write(_file(id, 'team.json'), {'updatedAt': now, 'team': team});

    final Map<String, dynamic> mem =
        await _read(_file(id, 'memory.json')) ??
            <String, dynamic>{'events': <dynamic>[], 'notes': <dynamic>[]};
    mem['facts'] = {
      'businessName': answers['name'],
      'businessType': answers['type'],
      'services': answers['services'],
      'serviceArea': answers['area'],
      'contact': answers['contact'],
      'tasksHandedOff': answers['tasks'],
      'hoursPerWeekForBots': answers['hours'],
      'quotesNeedApproval': '${answers['quoteGate']}'.startsWith('Yes'),
      'appointmentsNeedApproval': '${answers['apptGate']}'.startsWith('Yes'),
    };
    mem['bots'] = {
      for (final t in team)
        '${t['key']}': {
          'name': t['name'],
          'duties': t['duties'],
          'gates': t['gates'],
        },
    };
    final events = List<dynamic>.from(mem['events'] as List? ?? []);
    events.add({
      'at': now,
      'bot': 'director',
      'text': old == null
          ? 'Onboarding interview completed.'
          : 'Onboarding interview redone; profile updated.',
    });
    mem['events'] = events;
    await _write(_file(id, 'memory.json'), mem);
    await setActive(id);
    return id;
  }

  Future<List<ClientSummary>> listClients() async {
    final d = Directory('${root.path}/clients');
    if (!await d.exists()) return [];
    final out = <ClientSummary>[];
    await for (final e in d.list()) {
      if (e is! Directory) continue;
      final id = e.path.split(RegExp(r'[\\/]')).last;
      final p = await _read(_file(id, 'profile.json'));
      if (p == null) continue;
      final a = (p['answers'] as Map?) ?? {};
      out.add(ClientSummary(
          id, '${a['name'] ?? id}', '${a['type'] ?? ''}', '${p['updatedAt'] ?? ''}'));
    }
    out.sort((a, b) => b.updated.compareTo(a.updated));
    return out;
  }

  Future<String?> activeClientId() async =>
      (await _read(_activeFile))?['activeClientId'] as String?;

  Future<void> setActive(String id) =>
      _write(_activeFile, {'activeClientId': id});

  Future<Map<String, dynamic>?> loadMemory(String id) =>
      _read(_file(id, 'memory.json'));

  /// Bots call this to record something they did (e.g. "Quote #4 sent").
  /// [bot] is one of: director, cust, mkt, ops, fin.
  Future<void> logEvent(String id, String bot, String text) async {
    final mem = await _read(_file(id, 'memory.json'));
    if (mem == null) return;
    final ev = List<dynamic>.from(mem['events'] as List? ?? []);
    ev.add({'at': DateTime.now().toIso8601String(), 'bot': bot, 'text': text});
    mem['events'] = ev;
    await _write(_file(id, 'memory.json'), mem);
  }

  /// The owner (or a bot) adds a lasting fact: "Prefers texts after 5pm".
  Future<void> addNote(String id, String text) async {
    final mem = await _read(_file(id, 'memory.json'));
    if (mem == null) return;
    final notes = List<dynamic>.from(mem['notes'] as List? ?? []);
    notes.add({'at': DateTime.now().toIso8601String(), 'text': text});
    mem['notes'] = notes;
    await _write(_file(id, 'memory.json'), mem);
  }

  /// Plain-text briefing a bot reads before it works for this client.
  /// [botKey] is one of: director, cust, mkt, ops, fin.
  Future<String> botContext(String id, String botKey) async {
    final mem = await loadMemory(id);
    if (mem == null) return '';
    final f = (mem['facts'] as Map?) ?? {};
    final mine = ((mem['bots'] as Map?)?[botKey] as Map?) ?? {};
    final events = List<dynamic>.from(mem['events'] as List? ?? []);
    final recent =
        events.length > 10 ? events.sublist(events.length - 10) : events;
    final notes = List<dynamic>.from(mem['notes'] as List? ?? []);
    final b = StringBuffer()
      ..writeln('CLIENT: ${f['businessName']} (${f['businessType']}), area: ${f['serviceArea']}')
      ..writeln('SERVICES AND PRICES: ${f['services']}')
      ..writeln('OWNER CONTACT: ${f['contact']}')
      ..writeln('QUOTES NEED OWNER APPROVAL: ${f['quotesNeedApproval']}')
      ..writeln('APPOINTMENTS NEED OWNER APPROVAL: ${f['appointmentsNeedApproval']}')
      ..writeln('YOUR ROLE: ${mine['name'] ?? botKey}');
    for (final d in (mine['duties'] as List? ?? [])) {
      b.writeln('- duty: $d');
    }
    for (final g in (mine['gates'] as List? ?? [])) {
      b.writeln('- gate: $g');
    }
    if (notes.isNotEmpty) {
      b.writeln('NOTES:');
      for (final n in notes) {
        b.writeln('- ${(n as Map)['text']}');
      }
    }
    if (recent.isNotEmpty) {
      b.writeln('RECENT ACTIVITY:');
      for (final e in recent) {
        final m = e as Map;
        b.writeln('- ${m['at']} [${m['bot']}] ${m['text']}');
      }
    }
    return b.toString();
  }
}
