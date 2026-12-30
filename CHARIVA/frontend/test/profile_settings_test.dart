import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';
import 'package:chariva/pages/profile_settings_page.dart';
import 'package:chariva/state/app_state.dart';

void main() {
  final app = AppState.instance;

  setUp(() {
    app.clearAllSaved();
    app.resetPreferences();
    app.clearQuizHistory();
    app.clearActivityLog();
    app.clearRecentActivity();
    app.setGuestName('Guest');
  });

  test('AppState persists preferences, guest name, quiz history and activity log', () {
    app.setGuestName('Asha');
    app.setDarkMode(true);
    app.setFontScale(1.2);
    app.setLanguage('Tamil');
    app.toggleFavorite('i1');
    app.recordQuizResult('Mythology', 8, 10);

    app.guestName = 'Guest';
    app.darkMode = false;
    app.fontScale = 1.0;
    app.language = 'English';
    app.quizHistory.clear();
    app.reloadSaved();

    expect(app.guestName, 'Asha');
    expect(app.darkMode, isTrue);
    expect(app.fontScale, closeTo(1.2, 0.001));
    expect(app.language, 'Tamil');
    expect(app.quizHistory, hasLength(1));
    expect(app.quizHistory.first['score'], 8);
    expect(app.bestQuizPercent, 80);
    expect(app.activityLog, isNotEmpty);
  });

  testWidgets('profile settings page edits guest name, toggles dark mode, adjusts text and shows quiz history', (tester) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    app.recordQuizResult('Epics', 9, 10);

    await tester.pumpWidget(const MaterialApp(home: ProfileSettingsPage()));
    await tester.pump();

    expect(find.text('Guest Profile & Settings'), findsOneWidget);
    expect(find.text('App Preferences'), findsOneWidget);
    expect(find.text('Saved Activities'), findsOneWidget);
    expect(find.text('Quiz History'), findsOneWidget);
    expect(find.text('Epics Quiz'), findsOneWidget);
    expect(find.text('9 / 10 (90%)'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit guest name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('guestNameField')), 'Meera');
    await tester.tap(find.byKey(const Key('guestNameSaveButton')));
    await tester.pumpAndSettle();
    expect(app.guestName, 'Meera');
    expect(find.text('Meera'), findsOneWidget);

    final darkSwitch = find.byKey(const Key('prefDarkMode'));
    await tester.ensureVisible(darkSwitch);
    await tester.pump();
    await tester.tap(darkSwitch);
    await tester.pump();
    expect(app.darkMode, isTrue);

    final langDrop = find.byKey(const Key('prefLanguage'));
    await tester.ensureVisible(langDrop);
    await tester.pump();
    await tester.tap(langDrop);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hindi').last);
    await tester.pump();
    expect(app.language, 'Hindi');
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile settings shows app version and Android version card inside APK', (tester) async {
    tester.view.physicalSize = const Size(440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ProfileSettingsPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('About & App Version'), findsOneWidget);
    expect(find.byKey(const Key('appVersionValue')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('appVersionValue'))).data, '1.0.0 (Build 1)');
    expect(tester.widget<Text>(find.byKey(const Key('appPackageValue'))).data, 'com.chariva.chariva');
    expect(tester.widget<Text>(find.byKey(const Key('deviceAndroidVersionText'))).data, contains('Android'));
    expect(find.byKey(const Key('androidCompatibilityText')), findsOneWidget);
    expect(find.byKey(const Key('appVersionValue')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CharivaApp switches to dark theme mode when darkMode enabled', (tester) async {
    app.setDarkMode(true);
    await tester.pumpWidget(const CharivaApp());
    await tester.pump();
    final appWidget = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(appWidget.themeMode, ThemeMode.dark);
    app.setDarkMode(false);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
