import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chariva/pages/saved_collection_page.dart';
import 'package:chariva/services/connectivity_service.dart';
import 'package:chariva/state/app_state.dart';
import 'package:chariva/state/offline_library.dart';

void main() {
  final app = AppState.instance;

  setUp(() {
    app.clearAllSaved();
    ConnectivityService.instance.reset();
  });
  tearDown(() {
    app.clearAllSaved();
    ConnectivityService.instance.reset();
  });

  test('saved characters, stories, favourites and bookmarks survive cold reload from snapshots', () {
    app.toggleFavorite('i1');
    app.toggleBookmarkCharacter('i14');
    app.toggleBookmarkStory('i2');

    expect(OfflineLibrary.cachedCount, 3);
    OfflineLibrary.debugResetMemory();

    expect(OfflineLibrary.getSnapshot('i1')!.name, 'Lord Ganesha');
    expect(OfflineLibrary.getSnapshot('i14')!.name, 'Tenali Rama');
    expect(OfflineLibrary.getSnapshot('i2')!.story.length, greaterThan(80));
    expect(OfflineLibrary.resolve('i2')!.story, OfflineLibrary.getSnapshot('i2')!.story);

    // Removing favourite keeps snapshot only if also bookmarked elsewhere; here i1 only favourite -> removed
    app.removeFavorite('i1');
    OfflineLibrary.debugResetMemory();
    expect(OfflineLibrary.getSnapshot('i1'), isNull);
    expect(OfflineLibrary.getSnapshot('i14'), isNotNull);
    expect(OfflineLibrary.cachedCount, 2);
  });

  testWidgets('saved collection renders snapshots in offline mode and restores online banner', (tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    app.toggleFavorite('i1');
    app.toggleBookmarkCharacter('i4');
    app.toggleBookmarkStory('i2');

    // Simulate only snapshot storage available by adding a synthetic id? Use real IDs saved offline.
    ConnectivityService.instance.setOnline(false);
    expect(ConnectivityService.instance.isOnline, isFalse);

    await tester.pumpWidget(const MaterialApp(home: SavedCollectionPage()));
    await tester.pump();

    expect(find.textContaining('offline mode active'), findsOneWidget);
    expect(find.text('Favourite Characters (1)'), findsOneWidget);
    expect(find.text('Bookmarked Characters (1)'), findsOneWidget);
    expect(find.text('Bookmarked Stories (1)'), findsOneWidget);
    expect(find.text('Story of Hanuman'), findsOneWidget);

    ConnectivityService.instance.setOnline(true);
    await tester.pump();
    expect(find.textContaining('offline mode active'), findsNothing);
    expect(find.textContaining('Saved offline on this device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('offline service worker precaches all 39 portrait images and is registered in index.html', () {
    final sw = File('web/assets/offline_sw.js');
    expect(sw.existsSync(), isTrue);
    final swContent = sw.readAsStringSync();
    expect(swContent.contains('chariva-portraits-v1'), isTrue);
    final assetFiles = Directory('assets/images').listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList();
    expect(assetFiles.length, 39);
    for (final f in assetFiles) {
      final id = f.uri.pathSegments.last.replaceAll('char_', '').replaceAll('.png', '');
      expect(swContent.contains("'$id'"), isTrue, reason: 'SW precache missing $id');
    }
    final html = File('web/index.html').readAsStringSync();
    expect(html.contains("register('assets/offline_sw.js'"), isTrue);
  });
}
