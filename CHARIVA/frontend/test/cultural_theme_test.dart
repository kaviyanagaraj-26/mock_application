import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chariva/main.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/pages/detail_page.dart';
import 'package:chariva/models/character.dart';
import 'package:chariva/theme/indian_theme.dart';
import 'package:chariva/widgets/cultural_art.dart';
import 'package:chariva/state/app_state.dart';

void main() {
  setUp(() {
    AppState.instance.setDarkMode(false);
    AppState.instance.setCompactCards(false);
  });

  test('Indian palette theme uses traditional maroon, saffron and sandalwood with serif display headings', () {
    final light = buildIndianTheme(dark: false);
    expect(light.scaffoldBackgroundColor, IndianColors.sandalwood);
    expect(light.colorScheme.primary, IndianColors.sindoor);
    expect(light.textTheme.headlineMedium?.fontFamily, 'Georgia');
    final dark = buildIndianTheme(dark: true);
    expect(dark.brightness, Brightness.dark);
  });

  testWidgets('cultural widgets render rangoli, toran, lotus and arch frame cleanly at phone and wide sizes', (tester) async {
    for (final size in [const Size(360, 640), const Size(1280, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildIndianTheme(dark: false),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(width: 300, height: 240, child: CustomPaint(painter: RangoliPainter())),
                  const SizedBox(width: 300, height: 18, child: CustomPaint(painter: ToranPainter())),
                  const OrnamentDivider(),
                  ArchFrame(width: 100, height: 120, child: Image.asset(imageAssetFor('i1'))),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets('home renders premium indian cultural UI and smooth navigation into detail page', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CharivaApp());
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(ArchFrame), findsWidgets);
    expect(find.text('Featured Characters'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final featured = find.text('Lord Ganesha').first;
    await tester.ensureVisible(featured);
    await tester.pumpAndSettle();
    await tester.tap(featured);
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    expect(find.text('Traditional Story'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
