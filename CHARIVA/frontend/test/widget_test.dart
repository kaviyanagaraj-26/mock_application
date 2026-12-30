import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/pages/detail_page.dart';
import 'package:chariva/models/character.dart';
import 'package:chariva/data/character_lore.dart';

void main() {
  test('Indian character collection spans mythology, folklore, epics and regional cultures', () {
    final cats = characters.map((c) => c.category).toSet();
    expect(cats.containsAll(['Mythology', 'Folklore', 'Epics', 'Regional']), isTrue);
    expect(characters.length, greaterThanOrEqualTo(35));
  });

  test('every character has a generated portrait asset and profile fields', () {
    for (final c in characters) {
      expect(File(imageAssetFor(c.id)).existsSync(), isTrue, reason: 'missing image for ${c.name}');
      expect(c.name.isNotEmpty && c.origin.isNotEmpty && c.description.isNotEmpty && c.story.isNotEmpty, isTrue);
    }
  });

  testWidgets('welcome screen offers guest entry without login', (tester) async {
    await tester.pumpWidget(const CharivaApp());
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard renders categories and featured characters at phone size', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    expect(find.text('Featured Characters'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ganesha detail page renders portrait, origin, background and story', (tester) async {
    final ganesha = characters.firstWhere((c) => c.name == 'Lord Ganesha');
    await tester.pumpWidget(MaterialApp(home: DetailPage(character: ganesha, isFavorite: false, onToggleFavorite: () {})));
    await tester.pump();
    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Background'), findsOneWidget);
    expect(find.text('Traditional Story'), findsOneWidget);
    expect(find.text(ganesha.origin, findRichText: true), findsWidgets);
    expect(find.byType(Image), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('all characters have cultural significance, facts, symbols and morals', () {
    for (final c in characters) {
      final lore = loreFor(c);
      expect(lore.culturalSignificance.length, greaterThan(30));
      expect(lore.interestingFacts.length, greaterThanOrEqualTo(3));
      expect(lore.symbols, isNotEmpty);
      expect(lore.moral, isNotEmpty);
    }
  });

  testWidgets('detail page shows illustrations, cultural significance, facts and reading controls', (tester) async {
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final hanuman = characters.firstWhere((c) => c.name == 'Hanuman');
    await tester.pumpWidget(MaterialApp(home: DetailPage(character: hanuman, isFavorite: false, onToggleFavorite: () {})));
    await tester.pump();
    expect(find.text('Illustrations', skipOffstage: false), findsOneWidget);
    expect(find.text('Cultural Significance', skipOffstage: false), findsOneWidget);
    expect(find.text('Interesting Facts', skipOffstage: false), findsOneWidget);
    expect(find.text('Related Characters', skipOffstage: false), findsOneWidget);
    expect(find.textContaining('Moral:', skipOffstage: false), findsOneWidget);

    final mural = find.text('Temple Mural');
    await tester.ensureVisible(mural);
    await tester.pump();
    await tester.tap(mural);
    await tester.pump();
    expect(tester.takeException(), isNull);

    final incFinder = find.byTooltip('Increase font size');
    await tester.ensureVisible(incFinder);
    await tester.pumpAndSettle();
    await tester.tap(incFinder);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
