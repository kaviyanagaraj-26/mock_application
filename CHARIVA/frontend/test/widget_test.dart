import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(412, 915),
    const Size(800, 1280),
    const Size(1280, 800),
  ]) {
    testWidgets('responsive layout at ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const CharivaApp());
      expect(find.text('CHARIVA'), findsOneWidget);
      expect(find.text('Anansi'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Anansi').first);
      await tester.pumpAndSettle();
      expect(find.text('The Story'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
