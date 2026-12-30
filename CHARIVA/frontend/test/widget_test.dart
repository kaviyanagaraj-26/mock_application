import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';

Future<void> enterAsGuest(WidgetTester tester) async {
  await tester.pumpWidget(const CharivaApp());
  final btn = find.text('Continue as Guest');
  await tester.ensureVisible(btn);
  await tester.pumpAndSettle();
  await tester.tap(btn);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('welcome screen shows intro and guest access', (tester) async {
    await tester.pumpWidget(const CharivaApp());
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(412, 915),
    const Size(800, 1280),
    const Size(1280, 800),
  ]) {
    testWidgets('dashboard responsive at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await enterAsGuest(tester);
      expect(find.text('Featured Characters'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Recently Viewed Stories'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('can open character detail from dashboard', (tester) async {
    await enterAsGuest(tester);
    final anansi = find.text('Anansi').first;
    await tester.ensureVisible(anansi);
    await tester.pumpAndSettle();
    await tester.tap(anansi);
    await tester.pumpAndSettle();
    expect(find.text('The Story'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
