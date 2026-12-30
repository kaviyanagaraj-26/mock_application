import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/main.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/pages/detail_page.dart';
import 'package:chariva/models/character.dart';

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
}
