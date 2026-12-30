import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/models/character.dart';
import 'package:chariva/pages/detail_page.dart';
import 'package:chariva/state/app_state.dart';

void main() {
  final app = AppState.instance;
  setUp(() => app.clearAllSaved());

  test('AppState toggles and removes favourites, character bookmarks and story bookmarks', () {
    expect(app.isFavorite('i1'), isFalse);
    app.toggleFavorite('i1');
    expect(app.isFavorite('i1'), isTrue);
    app.toggleFavorite('i1');
    expect(app.isFavorite('i1'), isFalse);

    app.toggleBookmarkCharacter('i2');
    expect(app.isCharacterBookmarked('i2'), isTrue);
    app.removeBookmarkedCharacter('i2');
    expect(app.isCharacterBookmarked('i2'), isFalse);

    app.toggleBookmarkStory('i4');
    expect(app.isStoryBookmarked('i4'), isTrue);
    app.removeBookmarkedStory('i4');
    expect(app.isStoryBookmarked('i4'), isFalse);
  });

  testWidgets('detail page favourite and bookmark buttons save and remove via AppState', (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final ganesha = characters.firstWhere((c) => c.id == 'i1');
    await tester.pumpWidget(MaterialApp(home: DetailPage(character: ganesha, isFavorite: false, onToggleFavorite: () {})));
    await tester.pump();

    final favBtn = find.byKey(const Key('detailFavButton'));
    await tester.ensureVisible(favBtn);
    await tester.pump();
    await tester.tap(favBtn);
    await tester.pump();
    expect(app.isFavorite('i1'), isTrue);
    expect(find.text('Favourited'), findsOneWidget);

    await tester.tap(favBtn);
    await tester.pump();
    expect(app.isFavorite('i1'), isFalse);
    expect(find.text('Add Favourite'), findsOneWidget);

    final cbBtn = find.byKey(const Key('detailCharBookmarkButton'));
    await tester.tap(cbBtn);
    await tester.pump();
    expect(app.isCharacterBookmarked('i1'), isTrue);

    final sbBtn = find.byKey(const Key('detailStoryBookmarkButton'));
    await tester.tap(sbBtn);
    await tester.pump();
    expect(app.isStoryBookmarked('i1'), isTrue);

    await tester.tap(cbBtn);
    await tester.pump();
    expect(app.isCharacterBookmarked('i1'), isFalse);

    await tester.tap(sbBtn);
    await tester.pump();
    expect(app.isStoryBookmarked('i1'), isFalse);
    expect(tester.takeException(), isNull);
  });
}
