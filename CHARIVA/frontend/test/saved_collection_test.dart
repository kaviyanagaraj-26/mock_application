import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/pages/saved_collection_page.dart';
import 'package:chariva/pages/home_page.dart';
import 'package:chariva/state/app_state.dart';

void main() {
  final app = AppState.instance;
  setUp(() => app.clearAllSaved());
  tearDown(() => app.clearAllSaved());

  test('saved items persist locally and reload offline after simulated restart', () {
    app.toggleFavorite('i1');
    app.toggleBookmarkCharacter('i4');
    app.toggleBookmarkStory('i14');

    app.favorites.clear();
    app.bookmarkedCharacters.clear();
    app.bookmarkedStories.clear();
    expect(app.favorites, isEmpty);

    app.reloadSaved();
    expect(app.isFavorite('i1'), isTrue);
    expect(app.isCharacterBookmarked('i4'), isTrue);
    expect(app.isStoryBookmarked('i14'), isTrue);
  });

  testWidgets('saved collection page shows favourites and bookmarked stories offline and removes them', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    app.toggleFavorite('i1');
    app.toggleBookmarkCharacter('i5');
    app.toggleBookmarkStory('i2');

    await tester.pumpWidget(const MaterialApp(home: SavedCollectionPage()));
    await tester.pump();

    expect(find.text('Favourite Characters (1)'), findsOneWidget);
    expect(find.text('Bookmarked Characters (1)'), findsOneWidget);
    expect(find.text('Bookmarked Stories (1)'), findsOneWidget);
    expect(find.text('Story of Hanuman'), findsOneWidget);
    expect(find.textContaining('Offline', findRichText: true), findsNothing);
    expect(find.textContaining('Saved offline'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove favourite Lord Ganesha'));
    await tester.pump();
    expect(app.isFavorite('i1'), isFalse);
    expect(find.text('Favourite Characters (1)'), findsNothing);

    await tester.tap(find.text('Stories'));
    await tester.pump();
    expect(find.text('Story of Hanuman'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove story bookmark Hanuman'));
    await tester.pump();
    expect(app.isStoryBookmarked('i2'), isFalse);
    expect(find.text('No bookmarked stories saved yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved tab on home opens Saved Collection page', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    app.toggleFavorite('i3');
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.tap(find.text('Saved').last);
    await tester.pump();
    expect(find.text('Favourite Characters (1)'), findsOneWidget);
    expect(find.text('Goddess Durga'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
