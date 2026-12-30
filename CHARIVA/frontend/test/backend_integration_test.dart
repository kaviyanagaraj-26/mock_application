import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:chariva/models/character.dart';
import 'package:chariva/pages/profile_settings_page.dart';
import 'package:chariva/services/api_service.dart';
import 'package:chariva/services/app_sync.dart';
import 'package:chariva/services/connectivity_service.dart';
import 'package:chariva/state/app_state.dart';
import 'package:chariva/state/offline_library.dart';

http.Response jres(Object obj, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(obj)),
    status,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

class FakeBackend {
  FakeBackend() {
    final base = allCharacters.where((c) => c.name != 'Panchatantra Animals').toList();
    var id = 1;
    // Mirror real C++ seed IDs for key characters.
    const known = {
      'Anansi': 1, 'Mulan': 2, 'King Arthur': 3, 'Scheherazade': 4, 'Momotaro': 5, 'Tenali Rama': 6,
      'Lord Ganesha': 7, 'Hanuman': 8, 'Goddess Durga': 9, 'Lord Krishna': 10,
    };
    for (final c in base) {
      final cid = known[c.name] ?? id;
      id = cid >= id ? cid + 1 : id;
      characters.add({'id': cid, 'name': c.name, 'origin': c.origin, 'description': c.description});
    }
    nextCharId = id;
  }

  late int nextCharId;
  final List<Map<String, dynamic>> characters = [];
  final Set<int> favourites = {};
  final List<Map<String, dynamic>> bookmarks = [];
  int nextBookmarkId = 1;
  Map<String, dynamic> preferences = {'theme': 'warm', 'fontScale': 1.0, 'language': 'en', 'notifications': true};
  final List<Map<String, dynamic>> quizzes = [
    {
      'id': 1,
      'title': 'World Folklore Basics',
      'questions': [
        {'question': 'Q?', 'options': ['A', 'B'], 'answerIndex': 1},
      ],
    },
  ];
  final List<Map<String, dynamic>> quizScores = [];
  final List<String> log = [];
  bool offline = false;

  http.Client get client => MockClient((req) async {
    if (offline) throw http.ClientException('Connection refused', req.url);
    final path = req.url.path;
    final body = req.body.isEmpty ? <String, dynamic>{} : jsonDecode(req.body) as Map<String, dynamic>;
    log.add('${req.method} ${req.url.path}${req.url.hasQuery ? '?${req.url.query}' : ''} ${req.body}');

    if (path == '/api/health') {
      return jres({'status': 'ok', 'service': 'chariva-api'}, 200);
    }
    if (path == '/api/characters') {
      if (req.method == 'GET') {
        final q = (req.url.queryParameters['search'] ?? '').toLowerCase();
        final list = characters.where((c) => (c['name'] as String).toLowerCase().contains(q)).toList();
        return jres(list, 200);
      }
      if (req.method == 'POST') {
        final row = {...body, 'id': nextCharId++};
        characters.add(row);
        return jres(row, 201);
      }
    }
    if (path == '/api/favourites') {
      if (req.method == 'GET') {
        return jres(favourites.map((id) => {'characterId': id}).toList(), 200);
      }
      if (req.method == 'POST') {
        final cid = (body['characterId'] as num).toInt();
        favourites.add(cid);
        return jres({'characterId': cid, 'isFavourite': true}, 201);
      }
    }
    if (path.startsWith('/api/favourites/')) {
      final cid = int.tryParse(path.split('/').last) ?? -1;
      if (req.method == 'DELETE') {
        if (!favourites.remove(cid)) {
          return jres(favourites.map((id) => {'characterId': id}).toList(), 404);
        }
        return jres(favourites.map((id) => {'characterId': id}).toList(), 200);
      }
    }
    if (path == '/api/bookmarks') {
      if (req.method == 'GET') return jres(bookmarks, 200);
      if (req.method == 'POST') {
        final row = {
          'id': nextBookmarkId++,
          'type': body['type'] ?? 'story',
          'itemId': body['itemId'] ?? 0,
          'note': body['note'] ?? '',
        };
        bookmarks.add(row);
        return jres(row, 201);
      }
    }
    if (path.startsWith('/api/bookmarks/')) {
      final id = int.tryParse(path.split('/').last) ?? -1;
      final idx = bookmarks.indexWhere((b) => b['id'] == id);
      if (req.method == 'PUT' || req.method == 'PATCH') {
        if (idx == -1) return http.Response('{"error":"Bookmark not found"}', 404);
        bookmarks[idx] = {...bookmarks[idx], ...body, 'id': id};
        return jres(bookmarks[idx]);
      }
      if (req.method == 'DELETE') {
        if (idx == -1) return http.Response('{"error":"Bookmark not found"}', 404);
        bookmarks.removeAt(idx);
        return http.Response('{}', 200);
      }
    }
    if (path == '/api/preferences') {
      if (req.method == 'GET') return jres(preferences, 200);
      if (req.method == 'PUT' || req.method == 'PATCH') {
        preferences = {...preferences, ...body};
        return jres(preferences, 200);
      }
    }
    if (path == '/api/quizzes') {
      if (req.method == 'GET') return jres(quizzes, 200);
      if (req.method == 'POST') {
        final q = {
          'id': quizzes.length + 1,
          'title': body['title'],
          'questions': body['questions'],
        };
        quizzes.add(q);
        return jres(q, 201);
      }
    }
    if (path.startsWith('/api/quizzes/') && path.endsWith('/submit')) {
      final qid = int.tryParse(path.split('/')[3]) ?? -1;
      final q = quizzes.where((x) => x['id'] == qid).firstOrNull;
      if (q == null) return http.Response('{"error":"Quiz not found"}', 404);
      final qs = (q['questions'] as List).cast<Map<String, dynamic>>();
      final ans = (body['answers'] as List).cast<dynamic>();
      var score = 0;
      for (var i = 0; i < qs.length && i < ans.length; i++) {
        if (ans[i] == qs[i]['answerIndex']) score++;
      }
      final row = {
        'id': quizScores.length + 1,
        'quizId': qid,
        'score': score,
        'total': qs.length,
        'percentage': qs.isEmpty ? 0 : (score * 100 ~/ qs.length),
        'createdAt': '2026-12-30 12:00:00',
      };
      quizScores.insert(0, row);
      return jres(row, 200);
    }
    if (path == '/api/quiz-scores') {
      return jres(quizScores, 200);
    }
    return http.Response('{"error":"Not found"}', 404);
  });
}

void main() {
  final app = AppState.instance;
  const testBase = 'http://test-backend:8081';

  Future<void> settle() async {
    final s = app.syncDelegate;
    if (s is AppSync) await s.whenIdle();
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
  }

  Future<void> pumpUntilSettled(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() async {
        final s = app.syncDelegate;
        if (s is AppSync) await s.whenIdle();
        await Future<void>.delayed(const Duration(milliseconds: 10));
      });
      for (var j = 0; j < 5; j++) {
        await tester.pump(const Duration(milliseconds: 20));
      }
    }
  }

  setUp(() {
    app.attachBackendSync(null);
    app.clearAllSaved();
    app.resetPreferences();
    app.clearQuizHistory();
    app.clearActivityLog();
    app.backendUrl = '';
    app.serverQuizScores = [];
    app.setBackendStatus(connected: false, syncing: false, message: 'Not connected', characterCount: 0);
    ConnectivityService.instance.reset();
    OfflineLibrary.debugResetMemory();
  });

  tearDown(() {
    app.attachBackendSync(null);
    app.clearAllSaved();
    app.resetPreferences();
    app.backendUrl = '';
    ConnectivityService.instance.reset();
  });

  group('ApiService REST client', () {
    test('calls characters search, favourites, bookmarks, preferences and quiz endpoints', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: '$testBase/');

      final health = await api.getHealth();
      expect(health['status'], 'ok');

      final found = await api.getCharacters(search: 'Ganesha');
      expect(found, hasLength(1));
      expect(found.first['name'], 'Lord Ganesha');

      await api.addFavourite(7);
      expect(await api.getFavouriteIds(), [7]);
      expect(await api.removeFavourite(7), isTrue);
      expect(await api.removeFavourite(7), isFalse);

      final bm = await api.createBookmark(type: 'character', itemId: 7, note: 'app:i1');
      expect(bm['id'], isNotNull);
      final updated = await api.updateBookmark(bm['id'] as int, {'note': 'changed'});
      expect(updated, isTrue);
      expect(await api.deleteBookmark(bm['id'] as int), isTrue);
      expect(await api.deleteBookmark(bm['id'] as int), isFalse);

      final prefs = await api.updatePreferences({'theme': 'dark', 'fontScale': 1.25});
      expect(prefs['theme'], 'dark');
      expect(prefs['fontScale'], 1.25);

      final quiz = await api.createQuiz(title: 'Test Quiz', questions: [
        {'question': '2+2?', 'options': ['3', '4'], 'answerIndex': 1},
      ]);
      final sub = await api.submitQuiz(quiz['id'] as int, [1]);
      expect(sub['score'], 1);
      expect(sub['percentage'], 100);
      expect((await api.getQuizScores()), hasLength(1));

      expect(fake.log.any((l) => l.startsWith('GET /api/characters?search=Ganesha')), isTrue);
      expect(fake.log.any((l) => l.startsWith('DELETE /api/favourites/7 ')), isTrue);
    });

    test('throws ApiException on non-2xx responses and resolves default URLs', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      expect(ApiService.resolveBaseUrl('  https://api.example.com/ '), 'https://api.example.com');
      expect(ApiService.resolveBaseUrl(''), isNotEmpty);
      expect(ApiService.defaultBaseUrl(), isNotEmpty);
      expect(await api.deleteBookmark(99999), isFalse);
      try {
        await api.submitQuiz(99999, [0]);
        fail('expected ApiException');
      } on ApiException catch (e) {
        expect(e.statusCode, 404);
      }
    });
  });

  group('AppState + AppSync two-way REST sync', () {
    test('favourite toggle maps frontend Tenali id i14 to backend id 6 via POST and DELETE', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.toggleFavorite('i14');
      await app.syncBackendNow();
      expect(fake.favourites, contains(6));
      expect(app.favorites, contains('i14'));
      expect(app.backendConnected, isTrue);

      app.toggleFavorite('i14');
      await settle();
      expect(fake.favourites, isNot(contains(6)));
      expect(app.favorites, isNot(contains('i14')));
      expect(fake.log.where((l) => l.startsWith('DELETE /api/favourites/6')), isNotEmpty);
    });

    test('character and story bookmarks POST to backend and delete matching server row IDs', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.toggleBookmarkCharacter('i1');
      app.toggleBookmarkStory('3');
      await settle();

      final charRow = fake.bookmarks.where((b) => b['type'] == 'character').toList();
      final storyRow = fake.bookmarks.where((b) => b['type'] == 'story').toList();
      expect(charRow, hasLength(1));
      expect(storyRow, hasLength(1));
      expect(charRow.first['itemId'], 7);
      expect(storyRow.first['itemId'], 3);
      expect(charRow.first['note'], 'app:i1');

      // Tapping bookmark again must not create duplicate rows on server.
      app.toggleBookmarkCharacter('i1');
      app.toggleBookmarkCharacter('i1');
      await settle();
      expect(fake.bookmarks.where((b) => b['type'] == 'character' && b['note'] == 'app:i1'), hasLength(1));

      app.removeBookmarkedCharacter('i1');
      app.removeBookmarkedStory('3');
      await settle();
      expect(fake.bookmarks, isEmpty);
      expect(app.bookmarkedCharacters, isEmpty);
      expect(app.bookmarkedStories, isEmpty);
      expect(fake.log.where((l) => l.startsWith('DELETE /api/bookmarks/')), hasLength(3));
    });

    test('frontend-only character missing on server is created via POST before favouriting', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.toggleFavorite('i20');
      await settle();
      expect(fake.characters.any((c) => c['name'] == 'Panchatantra Animals'), isTrue);
      final created = fake.characters.firstWhere((c) => c['name'] == 'Panchatantra Animals');
      expect(fake.favourites, contains(created['id']));
    });

    test('preferences push PUT /api/preferences and pull GET applies server values', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.setDarkMode(true);
      app.setFontScale(1.2);
      app.setLanguage('Tamil');
      await settle();

      expect(fake.preferences['theme'], 'dark');
      expect(fake.preferences['darkMode'], isTrue);
      expect(fake.preferences['fontScale'], closeTo(1.2, 0.001));
      expect(fake.preferences['language'], 'ta');

      fake.preferences = {'theme': 'warm', 'fontScale': 1.1, 'language': 'en', 'notifications': false, 'compactCards': true};
      final sync = app.syncDelegate as AppSync;
      await sync.pullPreferences();
      expect(app.darkMode, isFalse);
      expect(app.fontScale, closeTo(1.1, 0.001));
      expect(app.language, 'English');
      expect(app.notificationsEnabled, isFalse);
      expect(app.compactCards, isTrue);
    });

    test('quiz completion submits answers to backend quiz and refreshes quiz-scores', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.recordQuizResult('Mythology', 3, 4);
      await settle();

      expect(fake.quizScores, isNotEmpty);
      expect(fake.quizScores.first['score'], 3);
      expect(fake.quizScores.first['total'], 4);
      expect(app.serverQuizScores.length, fake.quizScores.length);
      expect(app.quizHistory.first['score'], 3);
      expect(fake.log.where((l) => l.contains('/submit')), hasLength(1));
    });

    test('syncNow merges server and local favourites/bookmarks without losing local saves', () async {
      final fake = FakeBackend();
      fake.favourites.add(2); // Mulan
      fake.bookmarks.add({'id': 1, 'type': 'character', 'itemId': 7, 'note': 'Keep'}); // Ganesha
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);
      app.toggleFavorite('i2'); // local Hanuman before any sync completes
      await settle();

      final summary = await app.syncBackendNow();
      expect(summary, contains('Synced'));
      expect(app.favorites, containsAll(['2', 'i2']));
      expect(app.bookmarkedCharacters, contains('i1'));
      expect(fake.favourites, containsAll([2, 8]));
    });

    test('Work Offline switch prevents network calls while local saves still work', () async {
      final fake = FakeBackend();
      final api = ApiService(client: fake.client, baseUrl: testBase);
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);
      ConnectivityService.instance.setManualOffline(true);

      app.toggleFavorite('1');
      app.toggleBookmarkCharacter('2');
      final msg = await app.syncBackendNow();
      expect(msg, contains('skipped'));
      expect(app.favorites, contains('1'));
      expect(app.bookmarkedCharacters, contains('2'));
      expect(fake.log, isEmpty);
      expect(fake.favourites, isEmpty);
    });

    test('unreachable backend keeps local functionality and offline snapshots intact', () async {
      final fake = FakeBackend()..offline = true;
      final api = ApiService(client: fake.client, baseUrl: testBase, timeout: const Duration(milliseconds: 500));
      AppSync.attachTo(app, api: api);
      app.setBackendUrl(testBase);

      app.toggleFavorite('1');
      await settle();
      expect(app.favorites, contains('1'));
      expect(app.backendConnected, isFalse);

      await expectLater(app.syncBackendNow(), throwsA(anything));
      expect(app.backendConnected, isFalse);
      expect(app.backendStatusMessage, contains('working locally'));
    });
  });

  group('Settings backend UI controls', () {
    testWidgets('backend URL save, Sync Now and Load Server Prefs buttons work with REST client', (tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final fake = FakeBackend();
      fake.favourites.add(2);
      AppSync.attachTo(app, api: ApiService(client: fake.client, baseUrl: testBase));

      await tester.pumpWidget(const MaterialApp(home: ProfileSettingsPage()));

      final urlField = find.byKey(const Key('backendUrlField'));
      await tester.ensureVisible(urlField);
      await tester.pump();
      await tester.enterText(urlField, testBase);
      await tester.tap(find.byKey(const Key('backendUrlSaveButton')));
      await tester.pump();
      expect(app.backendUrl, testBase);

      final syncBtn = find.byKey(const Key('backendSyncNowButton'));
      await tester.ensureVisible(syncBtn);
      await tester.pump();
      await tester.tap(syncBtn);
      await pumpUntilSettled(tester);

      expect(find.text('Backend Connected'), findsOneWidget);
      expect(find.textContaining('Synced '), findsWidgets);
      expect(app.favorites, contains('2'));
      expect(tester.takeException(), isNull);

      final pullBtn = find.byKey(const Key('backendPullPrefsButton'));
      await tester.ensureVisible(pullBtn);
      await tester.pump();
      await tester.tap(pullBtn);
      await pumpUntilSettled(tester);
      expect(find.text('Loaded preferences from backend'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
