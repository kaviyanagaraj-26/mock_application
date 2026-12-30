import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'state/app_state.dart';

void main() {
  runApp(const CharivaApp());
}

class CharivaApp extends StatelessWidget {
  const CharivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final app = AppState.instance;
        return MaterialApp(
          title: 'CHARIVA',
          debugShowCheckedModeBanner: false,
          themeMode: app.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B3A2E), brightness: Brightness.light),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFFFF8F3),
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B3A2E), brightness: Brightness.dark),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFF1B1210),
          ),
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final clamped = mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.35).scale(app.fontScale);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(clamped.clamp(0.8, 1.5))),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const WelcomePage(),
        );
      },
    );
  }
}
