import 'dart:async';
import '../data/quiz_questions.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'api_service.dart';
import 'connectivity_service.dart';

class AppSync implements BackendSyncDelegate {
  AppSync({AppState? app, ApiService? api})
      : app = app ?? AppState.instance,
        api = api ?? ApiService();

  static AppSync? _active;

  static AppSync attachTo(AppState app, {ApiService? api}) {
    final existing = app.syncDelegate;
    if (existing is AppSync && api == null) return existing;
    final sync = AppSync(app: app, api: api);
    app.attachBackendSync(sync);
    _active = sync;
    return sync;
  }

  static AppSync? get active => _active;

  final AppState app;
  final ApiService api;

  String? _configuredUrl;
  bool _charMapReady = false;
  Future<void>? _charMapInFlight;
  final Map<String, int> _frontToBack = {};
  final Map<int, String> _backToFront = {};
  List<Map<String, dynamic>> _serverChars = [];

  Future<void> _chain = Future.value();

  bool get _networkAllowed => !ConnectivityService.instance.manualOffline;

  void _syncUrl() {
    final url = app.effectiveBackendUrl;
    if (_configuredUrl != url) {
      api.baseUrl = url;
      _configuredUrl = url;
      _charMapReady = false;
      _charMapInFlight = null;
      _frontToBack.clear();
      _backToFront.clear();
      _serverChars = [];
    }
  }

  Future<T> _serialize<T>(Future<T> Function() body) {
    final future = _chain.then((_) => body());
    _chain = future.then<void>((_) {}, onError: (Object _) {});
    return future;
  }

  Future<void> whenIdle() => _chain;

  void _markFailure(Object e) {
    app.setBackendStatus(
      connected: false,
      syncing: false,
      message: 'Backend unreachable (working locally)',
    );
  }

  void _markSuccess({int? characterCount, List<Map<String, dynamic>>? quizScores}) {
    app.setBackendStatus(
      connected: true,
      syncing: false,
      message: 'Backend connected',
      characterCount: characterCount,
      quizScores: quizScores,
    );
  }

  Future<void> _ensureCharacterMap({bool force = false}) {
    _syncUrl();
    if (_charMapReady && !force) return Future<void>.value();
    final inflight = _charMapInFlight;
    if (inflight != null) return inflight;
    final future = _loadCharacterMap();
    _charMapInFlight = future;
    return future.whenComplete(() {
      if (identical(_charMapInFlight, future)) _charMapInFlight = null;
    });
  }

  Future<void> _loadCharacterMap() async {
    final list = await api.getCharacters();
    final byName = <String, String>{
      for (final c in allCharacters) c.name.toLowerCase().trim(): c.id,
    };
    _frontToBack.clear();
    _backToFront.clear();
    _serverChars = list;
    for (final row in list) {
      final name = (row['name'] ?? '').toString().toLowerCase().trim();
      final id = (row['id'] as num?)?.toInt();
      if (id == null) continue;
      final frontId = byName[name];
      if (frontId != null) {
        _frontToBack[frontId] = id;
        _backToFront[id] = frontId;
      }
    }
    _charMapReady = true;
  }

  Future<int?> _backendIdFor(String frontId, {bool createIfMissing = true}) async {
    await _ensureCharacterMap();
    final existing = _frontToBack[frontId];
    if (existing != null) return existing;
    if (!createIfMissing) return null;
    StoryCharacter? ch;
    for (final c in allCharacters) {
      if (c.id == frontId) {
        ch = c;
        break;
      }
    }
    if (ch == null) return null;
    final created = await api.createCharacter({
      'name': ch.name,
      'origin': ch.origin,
      'era': ch.era,
      'emoji': ch.imageEmoji,
      'traits': ch.traits,
      'description': ch.description,
    });
    final id = (created['id'] as num?)?.toInt();
    if (id != null) {
      _frontToBack[frontId] = id;
      _backToFront[id] = frontId;
      _serverChars = [..._serverChars, created];
    }
    return id;
  }

  String? _frontIdForRow(Map<String, dynamic> row) {
    final note = (row['note'] ?? '').toString();
    if (note.startsWith('app:')) {
      final id = note.substring(4);
      if (allCharacters.any((c) => c.id == id)) return id;
    }
    final itemId = (row['itemId'] as num?)?.toInt();
    if (itemId != null) {
      final mapped = _backToFront[itemId];
      if (mapped != null) return mapped;
      final frontendNumeric = allCharacters.where((c) => c.id == '$itemId');
      if (frontendNumeric.isNotEmpty) return '$itemId';
    }
    return null;
  }

  bool _rowMatches(Map<String, dynamic> row, String kind, String frontId, int? backId) {
    final rowType = (row['type'] ?? 'story').toString();
    if (rowType != kind) return false;
    final note = (row['note'] ?? '').toString();
    if (note.startsWith('app:')) return note.substring(4) == frontId;
    if (backId != null) return (row['itemId'] as num?)?.toInt() == backId;
    return false;
  }

  @override
  Future<void> onFavouriteChanged(String id, bool added) {
    return _serialize(() async {
      if (!_networkAllowed) return;
      try {
        final bid = await _backendIdFor(id);
        if (bid == null) return;
        if (added) {
          await api.addFavourite(bid);
        } else {
          await api.removeFavourite(bid);
        }
        _markSuccess(characterCount: _serverChars.length);
      } catch (e) {
        _markFailure(e);
      }
    });
  }

  @override
  Future<void> onBookmarkChanged(String id, String kind, bool added) {
    return _serialize(() async {
      if (!_networkAllowed) return;
      try {
        final bid = await _backendIdFor(id);
        if (bid == null) return;
        final rows = await api.getBookmarks();
        final matches = rows.where((r) => _rowMatches(r, kind, id, bid)).toList();
        if (added) {
          if (matches.isEmpty) {
            await api.createBookmark(type: kind, itemId: bid, note: 'app:$id');
          }
        } else {
          for (final row in matches) {
            final rowId = (row['id'] as num?)?.toInt();
            if (rowId != null) await api.deleteBookmark(rowId);
          }
        }
        _markSuccess(characterCount: _serverChars.length);
      } catch (e) {
        _markFailure(e);
      }
    });
  }

  @override
  Future<void> onPreferencesChanged() {
    return _serialize(() async {
      if (!_networkAllowed) return;
      try {
        await api.updatePreferences(app.preferencesPayload());
        _markSuccess();
      } catch (e) {
        _markFailure(e);
      }
    });
  }

  @override
  Future<void> onSavedCleared(List<String> favs, List<String> charBms, List<String> storyBms) {
    return _serialize(() async {
      if (!_networkAllowed) return;
      try {
        final remoteFavIds = await api.getFavouriteIds();
        for (final bid in remoteFavIds) {
          await api.removeFavourite(bid);
        }
        final remoteBookmarks = await api.getBookmarks();
        for (final row in remoteBookmarks) {
          final rowId = (row['id'] as num?)?.toInt();
          if (rowId != null) await api.deleteBookmark(rowId);
        }
        _markSuccess();
      } catch (e) {
        _markFailure(e);
      }
    });
  }

  @override
  Future<void> onQuizCompleted(String category, int score, int total, List<int>? answers, List<QuizQuestion>? asked) {
    return _serialize(() async {
      if (!_networkAllowed) return;
      try {
        await _submitQuiz(category, score, total, answers: answers, asked: asked);
        final scores = await api.getQuizScores();
        _markSuccess(characterCount: _serverChars.length, quizScores: scores);
      } catch (e) {
        _markFailure(e);
      }
    });
  }

  Future<Map<String, dynamic>> _submitQuiz(
    String category,
    int score,
    int total, {
    List<int>? answers,
    List<QuizQuestion>? asked,
  }) async {
    final pool = (asked != null && asked.isNotEmpty) ? asked : quizForCategory(category).take(total > 0 ? total : 10).toList();
    final count = pool.length;
    final fingerprint = pool.map((q) => q.id).join('-');
    final title = 'CHARIVA $category Quiz [$fingerprint]';

    final answersList = <int>[];
    for (var i = 0; i < count; i++) {
      if (answers != null && i < answers.length) {
        answersList.add(answers[i]);
      } else if (answers == null && i < score) {
        answersList.add(pool[i].correctIndex);
      } else {
        final c = pool[i].correctIndex;
        answersList.add((c + 1) % (pool[i].options.isEmpty ? 1 : pool[i].options.length));
      }
    }

    final quizzes = await api.getQuizzes();
    int? foundId;
    for (final q in quizzes) {
      if ((q['title'] ?? '').toString() == title) {
        foundId = (q['id'] as num?)?.toInt();
        break;
      }
    }
    int quizId;
    if (foundId != null) {
      quizId = foundId;
    } else {
      final created = await api.createQuiz(
        title: title,
        characterId: 0,
        questions: pool.map((q) => <String, dynamic>{
          'question': q.question,
          'options': q.options,
          'answerIndex': q.correctIndex,
        }).toList(),
      );
      final createdId = (created['id'] as num?)?.toInt();
      if (createdId == null) {
        throw const ApiException(500, 'Could not create quiz on backend');
      }
      quizId = createdId;
    }
    return api.submitQuiz(quizId, answersList);
  }

  @override
  Future<String> pullPreferences() {
    return _serialize(() async {
      if (!_networkAllowed) throw const ApiException(0, 'Work Offline mode is enabled');
      try {
        final prefs = await api.getPreferences();
        app.applyServerPreferences(prefs);
        _markSuccess();
        return 'Loaded preferences from backend';
      } catch (e) {
        _markFailure(e);
        rethrow;
      }
    });
  }

  @override
  Future<String> syncNow() {
    return _serialize(() async {
      if (!_networkAllowed) {
        app.setBackendStatus(syncing: false, message: 'Work Offline mode is enabled');
        return 'Work Offline mode is enabled — sync skipped';
      }
      app.setBackendStatus(syncing: true, message: 'Syncing with backend...');
      try {
        await api.getHealth();
        await _ensureCharacterMap(force: true);

        final remoteFavIds = await api.getFavouriteIds();
        final remoteFrontFavs = <String>{};
        for (final bid in remoteFavIds) {
          final fid = _backToFront[bid];
          if (fid != null) remoteFrontFavs.add(fid);
        }

        for (final localFid in app.favorites.toList()) {
          if (!remoteFrontFavs.contains(localFid)) {
            final bid = await _backendIdFor(localFid);
            if (bid != null) await api.addFavourite(bid);
          }
        }
        app.mergeRemoteSaved(favorites: remoteFrontFavs);

        final remoteBms = await api.getBookmarks();
        final remoteCharBms = <String>{};
        final remoteStoryBms = <String>{};
        final remotePairKeys = <String>{};
        for (final row in remoteBms) {
          final kind = (row['type'] ?? 'story').toString();
          final fid = _frontIdForRow(row);
          if (fid == null) continue;
          remotePairKeys.add('$kind|$fid');
          if (kind == 'character') {
            remoteCharBms.add(fid);
          } else if (kind == 'story') {
            remoteStoryBms.add(fid);
          }
        }

        for (final fid in app.bookmarkedCharacters) {
          if (!remotePairKeys.contains('character|$fid')) {
            final bid = await _backendIdFor(fid);
            if (bid != null) {
              await api.createBookmark(type: 'character', itemId: bid, note: 'app:$fid');
            }
          }
        }
        for (final fid in app.bookmarkedStories) {
          if (!remotePairKeys.contains('story|$fid')) {
            final bid = await _backendIdFor(fid);
            if (bid != null) {
              await api.createBookmark(type: 'story', itemId: bid, note: 'app:$fid');
            }
          }
        }

        app.mergeRemoteSaved(charBookmarks: remoteCharBms, storyBookmarks: remoteStoryBms);

        await api.updatePreferences(app.preferencesPayload());
        final scores = await api.getQuizScores();

        _markSuccess(characterCount: _serverChars.length, quizScores: scores);
        final totalFavs = app.favorites.length;
        final totalBms = app.bookmarkedCharacters.length + app.bookmarkedStories.length;
        return 'Synced ${_serverChars.length} characters, $totalFavs favourites, $totalBms bookmarks, ${scores.length} quiz scores';
      } catch (e) {
        _markFailure(e);
        rethrow;
      }
    });
  }
}
