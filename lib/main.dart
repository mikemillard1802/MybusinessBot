import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';
import 'welcome_screen.dart';
import 'questionnaire_screen.dart';
import 'clients_screen.dart';

bool get isDesktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (isDesktop) {
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow(
      const WindowOptions(size: Size(460, 640), center: true, title: 'BizBot'),
      () async => windowManager.show(),
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'BizBot',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6B2D5C)),
          useMaterial3: true,
        ),
        routes: {
          '/': (_) => const WelcomeScreen(),
          '/questionnaire': (_) => const QuestionnaireScreen(),
          '/clients': (_) => const ClientsScreen(),
        },
      );
}
