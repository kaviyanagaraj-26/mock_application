import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'storage/local_store.dart';
import 'offline_library.dart';
import '../data/quiz_questions.dart' show QuizQuestion;
import '../services/api_service.dart' show ApiService;

abstract class BackendSyncDelegate {
  Future<void> onFavouriteChanged(String id, bool added);
  Future<void> onBookmarkChanged(String id, String kind, bool added);
  Future<void> onPreferencesChanged();
  Future<void> onSavedCleared(List<String> favs, List<String> charBms, List<String> storyBms);
  Future<void> onQuizCompleted(String category, int score, int total, List<int>? answers, List<QuizQuestion>? asked);
  Future<String> syncNow();
  Future<String> pullPreferences();
}

class AppState extends ChangeNotifier {
  AppState._() {
    _loadSaved();
  }

  static final AppState instance = AppState._();
  static const String _storageKey = 'chariva_saved_v1';

  bool isGuest = true;
  String guestName = 'Guest';
  final Set<String> favorites = {};
  final Set<String> bookmarkedCharacters = {};
  final Set<String> bookmarkedStories = {};
  final List<String> recentIds = ['2', '1', '3'];

  // Preferences
  bool darkMode = false;
  bool notificationsEnabled = true;
  bool compactCards = false;
  double fontScale = 1.0;
  String language = 'English';

  // Activity log and quiz history
  final List<String> activityLog = [];
  final List<Map<String, dynamic>> quizHistory = [];

  // Backend REST API configuration and status
  String backendUrl = '';
  bool backendConnected = false;
  bool backendSyncing = false;
  String backendStatusMessage = 'Not connected';
  int serverCharacterCount = 0;
  List<Map<String, dynamic>> serverQuizScores = [];

  BackendSyncDelegate? _sync;
  bool _remoteGuard = false;

  String get effectiveBackendUrl => ApiService.resolveBaseUrl(backendUrl);

  void attachBackendSync(BackendSyncDelegate? sync) {
    _sync = sync;
  }

  BackendSyncDelegate? get syncDelegate => _sync;

  Future<String> syncBackendNow() {
    final s = _sync;
    if (s == null) return Future<String>.value('Backend sync not configured');
    return s.syncNow();
  }

  void setBackendUrl(String url) {
    backendUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    _persist();
    notifyListeners();
  }

  void setBackendStatus({
    bool? connected,
    bool? syncing,
    String? message,
    int? characterCount,
    List<Map<String, dynamic>>? quizScores,
  }) {
    if (connected != null) backendConnected = connected;
    if (syncing != null) backendSyncing = syncing;
    if (message != null) backendStatusMessage = message;
    if (characterCount != null) serverCharacterCount = characterCount;
    if (quizScores != null) serverQuizScores = quizScores;
    notifyListeners();
  }

  static const Map<String, String> _langToCode = {
    'English': 'en',
    'Hindi': 'hi',
    'Tamil': 'ta',
    'Telugu': 'te',
    'Bengali': 'bn',
  };

  Map<String, dynamic> preferencesPayload() {
    return {
      'theme': darkMode ? 'dark' : 'warm',
      'darkMode': darkMode,
      'compactCards': compactCards,
      'fontScale': double.parse(fontScale.toStringAsFixed(2)),
      'notifications': notificationsEnabled,
      'language': _langToCode[language] ?? 'en',
      'guestMode': isGuest,
      'guestName': guestName,
    };
  }

  void applyServerPreferences(Map<String, dynamic> p) {
    _remoteGuard = true;
    try {
      if (p['darkMode'] is bool) {
        darkMode = p['darkMode'] as bool;
      } else if (p['theme'] is String) {
        darkMode = (p['theme'] as String).toLowerCase() == 'dark';
      }
      if (p['notifications'] is bool) {
        notificationsEnabled = p['notifications'] as bool;
      }
      if (p['compactCards'] is bool) {
        compactCards = p['compactCards'] as bool;
      }
      if (p['fontScale'] is num) {
        fontScale = (p['fontScale'] as num).toDouble().clamp(0.85, 1.35);
      }
      if (p['language'] is String) {
        final code = (p['language'] as String).toLowerCase();
        final match = _langToCode.entries.where((e) => e.value == code).map((e) => e.key).firstOrNull;
        language = match ?? (code == 'en' ? 'English' : language);
      }
      if (p['guestName'] is String && (p['guestName'] as String).trim().isNotEmpty) {
        guestName = (p['guestName'] as String).trim();
      }
      _persist();
      notifyListeners();
    } finally {
      _remoteGuard = false;
    }
  }

  void mergeRemoteSaved({
    Set<String>? favorites,
    Set<String>? charBookmarks,
    Set<String>? storyBookmarks,
  }) {
    _remoteGuard = true;
    try {
      if (favorites != null) {
        this.favorites.addAll(favorites);
      }
      if (charBookmarks != null) {
        bookmarkedCharacters.addAll(charBookmarks);
      }
      if (storyBookmarks != null) {
        bookmarkedStories.addAll(storyBookmarks);
      }
      OfflineLibrary.syncSavedIds(
        favorites: this.favorites,
        characters: bookmarkedCharacters,
        stories: bookmarkedStories,
      );
      _persist();
      notifyListeners();
    } finally {
      _remoteGuard = false;
    }
  }

  void _syncFav(String id, bool added) {
    final s = _sync;
    if (s == null || _remoteGuard) return;
    unawaited(s.onFavouriteChanged(id, added));
  }

  void _syncBm(String id, String kind, bool added) {
    final s = _sync;
    if (s == null || _remoteGuard) return;
    unawaited(s.onBookmarkChanged(id, kind, added));
  }

  void _syncPrefs() {
    final s = _sync;
    if (s == null || _remoteGuard) return;
    unawaited(s.onPreferencesChanged());
  }

  void _persist() {
    try {
      LocalStore.write(
        _storageKey,
        jsonEncode({
          'favorites': favorites.toList(),
          'bookmarkedCharacters': bookmarkedCharacters.toList(),
          'bookmarkedStories': bookmarkedStories.toList(),
          'recentIds': recentIds,
          'guestName': guestName,
          'darkMode': darkMode,
          'notificationsEnabled': notificationsEnabled,
          'compactCards': compactCards,
          'fontScale': fontScale,
          'language': language,
          'activityLog': activityLog.take(30).toList(),
          'quizHistory': quizHistory.take(50).toList(),
          'backendUrl': backendUrl,
        }),
      );
    } catch (_) {}
  }

  void _loadSaved() {
    try {
      final raw = LocalStore.read(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      favorites
        ..clear()
        ..addAll((map['favorites'] as List? ?? const []).map((e) => e.toString()));
      bookmarkedCharacters
        ..clear()
        ..addAll((map['bookmarkedCharacters'] as List? ?? const []).map((e) => e.toString()));
      bookmarkedStories
        ..clear()
        ..addAll((map['bookmarkedStories'] as List? ?? const []).map((e) => e.toString()));
      final rec = (map['recentIds'] as List? ?? const []).map((e) => e.toString()).toList();
      if (rec.isNotEmpty) {
        recentIds
          ..clear()
          ..addAll(rec.take(10));
      }
      if (map['guestName'] is String && (map['guestName'] as String).isNotEmpty) {
        guestName = map['guestName'] as String;
      }
      darkMode = map['darkMode'] == true;
      notificationsEnabled = map['notificationsEnabled'] != false;
      compactCards = map['compactCards'] == true;
      if (map['fontScale'] is num) fontScale = (map['fontScale'] as num).toDouble().clamp(0.85, 1.35);
      if (map['language'] is String) language = map['language'] as String;
      if (map['backendUrl'] is String) backendUrl = map['backendUrl'] as String;
      activityLog
        ..clear()
        ..addAll((map['activityLog'] as List? ?? const []).map((e) => e.toString()));
      quizHistory
        ..clear()
        ..addAll((map['quizHistory'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)));
    } catch (_) {}
  }

  void reloadSaved() {
    _loadSaved();
    notifyListeners();
  }

  String _stamp() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final dd = now.day.toString().padLeft(2, '0');
    final mo = now.month.toString().padLeft(2, '0');
    return '$dd/$mo $hh:$mm';
  }

  void _log(String message) {
    activityLog.insert(0, '${_stamp()}  •  $message');
    if (activityLog.length > 30) activityLog.removeRange(30, activityLog.length);
  }

  void continueAsGuest() {
    isGuest = true;
    notifyListeners();
  }

  bool isFavorite(String id) => favorites.contains(id);
  bool isCharacterBookmarked(String id) => bookmarkedCharacters.contains(id);
  bool isStoryBookmarked(String id) => bookmarkedStories.contains(id);

  void toggleFavorite(String id) {
    final added = !favorites.contains(id);
    if (!added) {
      favorites.remove(id);
      _log('Removed favourite ($id)');
    } else {
      favorites.add(id);
      _log('Added favourite ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    _syncFav(id, added);
  }

  void removeFavorite(String id) {
    final had = favorites.remove(id);
    _log('Removed favourite ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    if (had) _syncFav(id, false);
  }

  void toggleBookmarkCharacter(String id) {
    final added = !bookmarkedCharacters.contains(id);
    if (!added) {
      bookmarkedCharacters.remove(id);
      _log('Removed character bookmark ($id)');
    } else {
      bookmarkedCharacters.add(id);
      _log('Bookmarked character ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    _syncBm(id, 'character', added);
  }

  void removeBookmarkedCharacter(String id) {
    final had = bookmarkedCharacters.remove(id);
    _log('Removed character bookmark ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    if (had) _syncBm(id, 'character', false);
  }

  void toggleBookmarkStory(String id) {
    final added = !bookmarkedStories.contains(id);
    if (!added) {
      bookmarkedStories.remove(id);
      _log('Removed story bookmark ($id)');
    } else {
      bookmarkedStories.add(id);
      _log('Saved story offline ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    _syncBm(id, 'story', added);
  }

  void removeBookmarkedStory(String id) {
    final had = bookmarkedStories.remove(id);
    _log('Removed story bookmark ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
    if (had) _syncBm(id, 'story', false);
  }

  void clearAllSaved() {
    final prevFavs = favorites.toList();
    final prevChar = bookmarkedCharacters.toList();
    final prevStory = bookmarkedStories.toList();
    favorites.clear();
    bookmarkedCharacters.clear();
    bookmarkedStories.clear();
    OfflineLibrary.clear();
    _persist();
    notifyListeners();
    final s = _sync;
    if (s != null && !_remoteGuard) unawaited(s.onSavedCleared(prevFavs, prevChar, prevStory));
  }

  void setGuestName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    guestName = clean;
    _log('Updated guest profile name to $clean');
    _persist();
    notifyListeners();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void setNotificationsEnabled(bool value) {
    notificationsEnabled = value;
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void setCompactCards(bool value) {
    compactCards = value;
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void setFontScale(double value) {
    fontScale = value.clamp(0.85, 1.35);
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void setLanguage(String value) {
    language = value;
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void resetPreferences() {
    darkMode = false;
    notificationsEnabled = true;
    compactCards = false;
    fontScale = 1.0;
    language = 'English';
    _log('Reset app preferences to defaults');
    _persist();
    notifyListeners();
    _syncPrefs();
  }

  void clearRecentActivity() {
    recentIds.clear();
    _persist();
    notifyListeners();
  }

  void clearActivityLog() {
    activityLog.clear();
    _persist();
    notifyListeners();
  }

  void recordQuizResult(String category, int score, int total, {List<int>? answers, List<QuizQuestion>? asked}) {
    quizHistory.insert(0, {
      'category': category,
      'score': score,
      'total': total,
      'time': _stamp(),
    });
    if (quizHistory.length > 50) quizHistory.removeRange(50, quizHistory.length);
    _log('Completed $category quiz: $score/$total');
    _persist();
    notifyListeners();
    final s = _sync;
    if (s != null && !_remoteGuard) unawaited(s.onQuizCompleted(category, score, total, answers, asked));
  }

  void clearQuizHistory() {
    quizHistory.clear();
    _log('Cleared quiz history');
    _persist();
    notifyListeners();
  }

  int get quizzesTaken => quizHistory.length;

  double get bestQuizPercent {
    if (quizHistory.isEmpty) return 0;
    var best = 0.0;
    for (final q in quizHistory) {
      final t = (q['total'] as num?)?.toDouble() ?? 0;
      final s = (q['score'] as num?)?.toDouble() ?? 0;
      if (t > 0 && (s / t * 100) > best) best = s / t * 100;
    }
    return best.roundToDouble();
  }

  void markViewed(String id) {
    final changed = recentIds.isEmpty || recentIds.first != id;
    recentIds.remove(id);
    recentIds.insert(0, id);
    if (recentIds.length > 10) recentIds.removeLast();
    if (changed) _log('Viewed character $id');
    _persist();
    notifyListeners();
  }
}
