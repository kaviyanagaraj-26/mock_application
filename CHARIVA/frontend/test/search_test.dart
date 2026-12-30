import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/models/character.dart';
import 'package:chariva/utils/character_search.dart';

void main() {
  test('searchCharacters finds characters by name', () {
    expect(searchCharacters('Ganesha').any((c) => c.name == 'Lord Ganesha'), isTrue);
    expect(searchCharacters('anansi').first.name, 'Anansi');
  });

  test('searchCharacters finds characters by origin', () {
    expect(searchCharacters('Maharashtra').any((c) => c.name == 'Sant Tukaram'), isTrue);
    expect(searchCharacters('Japanese Folklore').any((c) => c.name == 'Momotaro'), isTrue);
  });

  test('searchCharacters finds characters by story text and keywords', () {
    expect(searchCharacters('modak').any((c) => c.name == 'Lord Ganesha'), isTrue);
    expect(searchCharacters('peach').any((c) => c.name == 'Momotaro'), isTrue);
    expect(searchCharacters('wisdom').isNotEmpty, isTrue);
    expect(searchCharacters('flute').any((c) => c.name == 'Lord Krishna'), isTrue);
  });

  test('multi-word search matches relevant results and handles empty/gibberish', () {
    final res = searchCharacters('Tamil Nadu');
    expect(res.isNotEmpty, isTrue);
    expect(searchCharacters('zzqxwvnotfound'), isEmpty);
    expect(searchCharacters(''), hasLength(characters.length));
  });

  testWidgets('home search bar finds by origin and story keyword and clears', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    final field = find.byKey(const Key('characterSearchField'));
    expect(field, findsOneWidget);

    await tester.enterText(field, 'Maharashtra');
    await tester.pump();
    expect(find.text('Sant Tukaram'), findsWidgets);
    expect(find.textContaining('results for "Maharashtra"'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(field, 'peach');
    await tester.pump();
    expect(find.text('Momotaro'), findsWidgets);

    await tester.enterText(field, 'zzqxwvnotfound');
    await tester.pump();
    expect(find.text('No characters found for "zzqxwvnotfound"'), findsOneWidget);

    await tester.tap(find.text('Clear Search'));
    await tester.pump();
    expect(find.text('Featured Characters'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
