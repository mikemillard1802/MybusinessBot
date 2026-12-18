import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/legacy.dart';

const welcomeText =
    "Hi, welcome to BizBot, your personal business optimization bot team of "
    "employees. I am your Business manager Acton. Let's begin with a short "
    "questionnaire to set up your business operations.\n\n"
    "Shall we begin? Enter Y or N. If no, we can do this when you are ready.";

const goodbyeText =
    "Sure, we can complete the startup interview later. In the meantime, think "
    "about the things you really need help with to make your business flow "
    "better and make you more money. Just activate me when ready. Goodbye.";

Future<void> openUrl(Uri uri) async {
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw Exception('Could not launch $uri');
  }
}

Future<void> webSearch(String q) =>
    openUrl(Uri.https('www.google.com', '/search', {'q': q}));

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  final _input = TextEditingController();
  String _message = welcomeText;
  bool _awaitingYN = true;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scale = CurvedAnimation(
        parent: _ctrl, curve: Curves.elasticOut, reverseCurve: Curves.easeInBack);
    _ctrl.forward(); // single bounce-open
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit(String raw) async {
    final text = raw.trim();
    _input.clear();
    if (text.isEmpty) return;
    final t = text.toLowerCase();
    if (_awaitingYN && (t == 'y' || t == 'n')) {
      t == 'y' ? _yes() : await _no();
    } else {
      await webSearch(text); // chat doubles as a search engine
    }
  }

  void _yes() {
    Navigator.pushNamed(context, '/questionnaire');
  }

  Future<void> _no() async {
    setState(() => _message = goodbyeText);
    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    await _ctrl.reverse(); // bounce-close
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      await windowManager.minimize(); // back to the inactive icon
    } else {
      await SystemNavigator.pop();
    }
    if (!mounted) return;
    setState(() => _message = welcomeText);
    _ctrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ScaleTransition(
          scale: _scale,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _input,
                      onSubmitted: _submit,
                      decoration: InputDecoration(
                        hintText: 'Type Y / N, or search the web…',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: () => _submit(_input.text)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      ElevatedButton(onPressed: _yes, child: const Text('Y')),
                      const SizedBox(width: 12),
                      ElevatedButton(onPressed: _no, child: const Text('N')),
                    ]),
                  ]),
                ),
              ),
              TextButton(
                onPressed: () =>
                    openUrl(Uri.https('validatorcrew-beta.streamlit.app', '/')),
                child: const Text('Biz_idea_validator'),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/clients'),
                child: const Text('Saved clients'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
