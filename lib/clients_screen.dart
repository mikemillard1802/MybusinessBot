import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'client_store.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key, this.store});
  final ClientStore? store;
  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  ClientStore? _store;
  List<ClientSummary> _list = [];
  String? _active;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = widget.store ?? await ClientStore.open();
    final l = await s.listClients();
    final a = await s.activeClientId();
    if (!mounted) return;
    setState(() {
      _store = s;
      _list = l;
      _active = a;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Open data folder',
            onPressed: _store == null
                ? null
                : () => launchUrl(Uri.file(_store!.root.path)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _list.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'No saved clients yet. Finish the interview to create one.',
                        textAlign: TextAlign.center),
                  ),
                )
              : ListView(children: [
                  for (final c in _list)
                    ListTile(
                      title: Text(c.name),
                      subtitle: Text(
                          '${c.type} · updated ${c.updated.split("T").first}'),
                      trailing: c.id == _active
                          ? const Chip(label: Text('Active'))
                          : null,
                      onTap: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ClientDetailScreen(
                                    store: _store!, id: c.id)));
                        _load();
                      },
                    ),
                ]),
    );
  }
}

class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.store, required this.id});
  final ClientStore store;
  final String id;
  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  Map<String, dynamic>? _mem;
  final _note = TextEditingController();
  String? _status;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final m = await widget.store.loadMemory(widget.id);
    if (mounted) setState(() => _mem = m);
  }

  Future<void> _addNote() async {
    final t = _note.text.trim();
    if (t.isEmpty) return;
    _note.clear();
    await widget.store.addNote(widget.id, t);
    await _load();
  }

  Future<void> _activate() async {
    await widget.store.setActive(widget.id);
    if (mounted) {
      setState(() => _status = "Active client set. The bots use this client's memory.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.id)),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
              onPressed: _activate, child: const Text('Make active client')),
        ),
        if (_status != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: Text(_status!)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _note,
              onSubmitted: (_) => _addNote(),
              decoration: const InputDecoration(
                  hintText: 'Add a note the bots should remember',
                  border: OutlineInputBorder()),
            ),
          ),
          IconButton(icon: const Icon(Icons.add), onPressed: _addNote),
        ]),
        const SizedBox(height: 16),
        const Text('What the bots remember',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        SelectableText(
          _mem == null
              ? 'Loading…'
              : const JsonEncoder.withIndent('  ').convert(_mem),
          style: const TextStyle(fontFamily: 'Consolas', fontSize: 12),
        ),
      ]),
    );
  }
}
