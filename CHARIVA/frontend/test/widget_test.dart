import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';

void main() {
  testWidgets('welcome screen shows intro and guest access', (tester) async {
    await tester.pumpWidget(const CharivaApp());
    expect(find.text('चरिवा  •  CHARIVA'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(412, 915),
    const Size(800, 1280),
  ]) {
    testWidgets('guest enters home responsively at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CharivaApp());
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.text('Anansi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
