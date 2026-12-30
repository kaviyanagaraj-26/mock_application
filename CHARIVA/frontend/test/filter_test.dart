import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/utils/category_filters.dart';

void main() {
  test('category filters cover mythology, folklore, epics, regional traditions and world', () {
    expect(mainCategoryFilters, containsAll(['Mythology', 'Folklore', 'Epics', 'Regional']));
    expect(categoryLabel('Regional'), 'Regional Traditions');
    for (final cat in mainCategoryFilters) {
      final res = filterByTaxonomy(category: cat);
      expect(res.isNotEmpty, isTrue, reason: 'category $cat should not be empty');
      if (cat != 'All') {
        expect(res.every((c) => c.category == cat), isTrue);
      }
    }
  });

  test('cultural classification and region filters work and combine with query', () {
    for (final cl in culturalClassifications) {
      final res = filterByTaxonomy(classification: cl);
      expect(res.isNotEmpty, isTrue, reason: 'classification $cl empty');
      if (cl != 'All') expect(res.every((c) => culturalClassificationOf(c) == cl), isTrue);
    }
    final southBhakti = filterByTaxonomy(classification: 'Bhakti & Poet Saints', region: 'South India');
    expect(southBhakti.isNotEmpty, isTrue);
    expect(southBhakti.every((c) => culturalClassificationOf(c) == 'Bhakti & Poet Saints' && regionGroupOf(c) == 'South India'), isTrue);
    final combined = filterByTaxonomy(category: 'Mythology', query: 'elephant');
    expect(combined.any((c) => c.name == 'Lord Ganesha'), isTrue);
    expect(combined.length, 1);
  });

  testWidgets('Stories tab category and classification chips filter character grid', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.text('Stories').last);
    await tester.pump();

    String countText() => (tester.widget(find.byKey(const Key('searchResultCount'))) as Text).data!;

    await tester.tap(find.textContaining('Mythology ('));
    await tester.pump();
    expect(countText(), '6 characters in Mythology');
    expect(find.text('Lord Ganesha'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Reset filters'));
    await tester.pump();
    expect(countText(), '39 characters');

    await tester.tap(find.textContaining('Regional Traditions ('));
    await tester.pump();
    expect(countText(), startsWith('14 characters in Regional'));
    expect(find.text('Gopal Bhar'), findsWidgets);

    await tester.tap(find.text('Bhakti & Poet Saints').first);
    await tester.pump();
    expect(int.parse(countText().split(' ').first), lessThan(14));
    expect(int.parse(countText().split(' ').first), greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
