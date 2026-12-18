import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'client_store.dart';

// Flutter version of the BA Bot interview from bizbot_setup.html.
// Test mode: nothing is sent, posted or charged.

class _Task {
  final String label, bot, duty;
  const _Task(this.label, this.bot, this.duty);
}

const _tasks = [
  _Task('Finding leads', 'cust', 'Find and follow up leads'),
  _Task('Quotes and customer messages', 'cust',
      'Draft quotes, answer customer messages, check interest'),
  _Task('Setting appointments', 'ops',
      'Check availability, propose and confirm appointments'),
  _Task('Social media and specials', 'mkt', 'Draft posts and timely specials'),
  _Task('Invoicing and payment chasing', 'ops',
      'Send invoices and payment reminders'),
  _Task('Sales and income tracking', 'fin',
      'Log sales and income, prepare tax-time summaries'),
];

const _botNames = {
  'cust': 'Customer Engagement Bot',
  'mkt': 'Marketing Bot',
  'ops': 'Operations Bot',
  'fin': 'Finance Bot',
};

const _yes = 'Yes, I approve each one';

class _Q {
  final String key, text;
  final List<String> options;
  final bool multi;
  const _Q(this.key, this.text, {this.options = const [], this.multi = false});
}

final _qs = <_Q>[
  const _Q('name',
      "Hi, I'm the BA Bot. I'll ask a few questions, then build your bot team. What's your business name?"),
  const _Q('type', 'What kind of work do you do?', options: [
    'Pest control',
    'Landscaping',
    'Cleaning',
    'Other contracting'
  ]),
  const _Q('services',
      'List your main services and typical prices, separated by commas.'),
  const _Q('area', 'Where do you work? City, parish or zip codes.'),
  _Q('tasks', 'Which jobs do you want to hand off? Tap all that apply, then Done.',
      multi: true, options: _tasks.map((t) => t.label).toList()),
  const _Q('quoteGate',
      'Should you approve every quote before it goes to a customer?',
      options: [_yes, 'No, send automatically']),
  const _Q('apptGate', 'And every appointment before it\'s confirmed?',
      options: [_yes, 'No, confirm automatically']),
  const _Q('hours', 'How many hours a week can you spend managing the bots?',
      options: ['1 hour or less', '2 hours', '3 or more']),
  const _Q('contact',
      'Last one: your email or phone, so the bots know where to send updates.'),
];

class _Msg {
  final String text;
  final bool me;
  _Msg(this.text, this.me);
}

class _Team {
  final String key, name;
  final List<String> duties, gates;
  _Team(this.key, this.name, this.duties, this.gates);
}

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key, this.store});
  final ClientStore? store;
  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _msgs = <_Msg>[];
  final _ans = <String, Object>{};
  final _sel = <String>{};
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int _i = 0;
  bool _done = false, _waiting = false, _copied = false;
  String? _saveStatus;

  @override
  void initState() {
    super.initState();
    _msgs.add(_Msg(_qs[0].text, false));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  void _say(String t, {bool me = false}) {
    setState(() => _msgs.add(_Msg(t, me)));
    _toBottom();
  }

  void _ask() {
    setState(() => _waiting = false);
    if (_i >= _qs.length) {
      _finish();
    } else {
      _say(_qs[_i].text);
    }
  }

  void _reply(_Q q, Object value, String shown) {
    _say(shown, me: true);
    setState(() {
      _ans[q.key] = value;
      _i++;
      _sel.clear();
      _waiting = true;
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _ask();
    });
  }

  void _sendText(_Q q) {
    final v = _input.text.trim();
    if (v.isEmpty) return;
    _input.clear();
    _reply(q, v, v);
  }

  bool get _merge => _ans['hours'] != '3 or more';

  List<String> _gates(String b) {
    switch (b) {
      case 'cust':
        return [
          _ans['quoteGate'] == _yes
              ? 'Quotes need your approval before sending'
              : 'Quotes send automatically',
          'Posts: you approve before anything goes live',
        ];
      case 'ops':
        return [
          _ans['apptGate'] == _yes
              ? 'Appointments need your approval before confirming'
              : 'Appointments confirm automatically',
          'Invoice template: you review once, then autopilot',
        ];
      case 'mkt':
        return ['Posts: you approve before anything goes live'];
      default:
        return ['Read-only tracking; you review the monthly summary'];
    }
  }

  List<_Team> _buildTeam() {
    final picked = (_ans['tasks'] as List<String>?) ?? <String>[];
    final team = <String, List<String>>{};
    for (final t in _tasks.where((t) => picked.contains(t.label))) {
      var b = t.bot;
      if (_merge && b == 'mkt') b = 'cust';
      if (_merge && b == 'fin') b = 'ops';
      team.putIfAbsent(b, () => []).add(t.duty);
    }
    return team.entries
        .map((e) => _Team(e.key, _botNames[e.key]!, e.value, _gates(e.key)))
        .toList();
  }

  String _plan() {
    final b = StringBuffer(
        'BizBot team for ${_ans['name']} (${_ans['type']}, ${_ans['area']})\n'
        'Services: ${_ans['services']}\nContact: ${_ans['contact']}\n\n'
        'Director: BA Bot (intake, governance, weekly metrics)\n');
    for (final t in _buildTeam()) {
      b.write('\n${t.name}\n- ${t.duties.join('\n- ')}\n'
          'Gates: ${t.gates.join('; ')}\n');
    }
    return b.toString();
  }

  Future<void> _finish() async {
    setState(() => _done = true);
    _say('Thanks. Here is the team I recommend for ${_ans['name']}.'
        '${_merge ? ' You have limited time, so I combined roles into fewer bots.' : ''}');
    try {
      final store = widget.store ?? await ClientStore.open();
      final id = await store.saveInterview(
        answers: Map<String, Object>.from(_ans),
        team: [
          for (final t in _buildTeam())
            {'key': t.key, 'name': t.name, 'duties': t.duties, 'gates': t.gates},
        ],
      );
      if (mounted) {
        setState(() => _saveStatus =
            'Saved as client "$id". Your bots will remember this profile.\nFolder: ${store.root.path}');
      }
    } catch (e) {
      if (mounted) setState(() => _saveStatus = 'Could not save your answers: $e');
      _toBottom();
    }
    _toBottom();
  }

  void _restart() {
    setState(() {
      _msgs
        ..clear()
        ..add(_Msg(_qs[0].text, false));
      _ans.clear();
      _sel.clear();
      _i = 0;
      _done = false;
      _waiting = false;
      _copied = false;
      _saveStatus = null;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _plan()));
    if (mounted) setState(() => _copied = true);
  }

  Widget _bubble(_Msg m) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: m.me ? cs.primary : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(m.text,
            style: TextStyle(color: m.me ? cs.onPrimary : cs.onSurface)),
      ),
    );
  }

  Widget _card(String title, List<String> duties, List<String> gates) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            for (final d in duties) Text('• $d'),
            const SizedBox(height: 4),
            Text('Gates: ${gates.join('; ')}', style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );

  Widget _controls() {
    if (_done) {
      return Wrap(spacing: 8, children: [
        FilledButton(
            onPressed: _copy, child: Text(_copied ? 'Copied' : 'Copy team plan')),
        OutlinedButton(onPressed: _restart, child: const Text('Start over')),
      ]);
    }
    if (_waiting || _i >= _qs.length) return const SizedBox.shrink();
    final q = _qs[_i];
    if (q.multi) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in q.options)
            FilterChip(
              label: Text(o),
              selected: _sel.contains(o),
              onSelected: (on) =>
                  setState(() => on ? _sel.add(o) : _sel.remove(o)),
            ),
        ]),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => _sel.isEmpty
              ? _say('Pick at least one.')
              : _reply(q, List<String>.from(_sel), _sel.join(', ')),
          child: const Text('Done'),
        ),
      ]);
    }
    if (q.options.isNotEmpty) {
      return Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in q.options)
          OutlinedButton(onPressed: () => _reply(q, o, o), child: Text(o)),
      ]);
    }
    return Row(children: [
      Expanded(
        child: TextField(
          controller: _input,
          autofocus: true,
          onSubmitted: (_) => _sendText(q),
          decoration: const InputDecoration(
              hintText: 'Your answer', border: OutlineInputBorder()),
        ),
      ),
      IconButton(icon: const Icon(Icons.send), onPressed: () => _sendText(q)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final team = _done ? _buildTeam() : <_Team>[];
    final picked = (_ans['tasks'] as List<String>?) ?? <String>[];
    return Scaffold(
      appBar: AppBar(title: const Text('BizBot Onboarding')),
      body: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Test mode: nothing is sent, posted or charged.',
                style: TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              children: [
                for (final m in _msgs) _bubble(m),
                if (_done) ...[
                  _card('BA Bot (Director)', [
                    'Intake, governance, weekly metrics, coordinates the team'
                  ], [
                    'You set every approval gate'
                  ]),
                  for (final t in team) _card(t.name, t.duties, t.gates),
                  if (_saveStatus != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(_saveStatus!, style: const TextStyle(fontSize: 12)),
                    ),
                  if (picked.contains('Sales and income tracking'))
                    _bubble(_Msg(
                        'Income tracking is for record keeping. Ask your tax preparer what they need.',
                        false)),
                ],
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(12), child: _controls()),
        ]),
      ),
    );
  }
}
