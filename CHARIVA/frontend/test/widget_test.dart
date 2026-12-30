import 'package:flutter_test/flutter_test.dart';
import 'package:chariva/main.dart';

void main() {
  testWidgets('CHARIVA home renders characters', (WidgetTester tester) async {
    await tester.pumpWidget(const CharivaApp());
    expect(find.text('CHARIVA'), findsOneWidget);
    expect(find.text('Anansi'), findsOneWidget);
  });
}
