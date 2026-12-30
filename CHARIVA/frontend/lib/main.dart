import 'dart:async';
import 'package:flutter/material.dart';
import 'pages/welcome_page.dart';
import 'services/app_sync.dart';
import 'state/app_state.dart';
import 'theme/indian_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppState.instance;
  AppSync.attachTo(app);
  runApp(const CharivaApp());
  unawaited(app.syncBackendNow().then((_) {}, onError: (Object _) {}));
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
          theme: buildIndianTheme(dark: false),
          darkTheme: buildIndianTheme(dark: true),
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
