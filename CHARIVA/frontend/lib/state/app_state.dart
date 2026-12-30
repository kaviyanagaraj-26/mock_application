import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'storage/local_store.dart';
import 'offline_library.dart';
import '../models/character.dart' show allCharacters;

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
    if (favorites.contains(id)) {
      favorites.remove(id);
      _log('Removed favourite ($id)');
    } else {
      favorites.add(id);
      _log('Added favourite ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void removeFavorite(String id) {
    favorites.remove(id);
    _log('Removed favourite ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void toggleBookmarkCharacter(String id) {
    if (bookmarkedCharacters.contains(id)) {
      bookmarkedCharacters.remove(id);
      _log('Removed character bookmark ($id)');
    } else {
      bookmarkedCharacters.add(id);
      _log('Bookmarked character ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void removeBookmarkedCharacter(String id) {
    bookmarkedCharacters.remove(id);
    _log('Removed character bookmark ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void toggleBookmarkStory(String id) {
    if (bookmarkedStories.contains(id)) {
      bookmarkedStories.remove(id);
      _log('Removed story bookmark ($id)');
    } else {
      bookmarkedStories.add(id);
      _log('Saved story offline ($id)');
    }
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void removeBookmarkedStory(String id) {
    bookmarkedStories.remove(id);
    _log('Removed story bookmark ($id)');
    OfflineLibrary.syncSavedIds(favorites: favorites, characters: bookmarkedCharacters, stories: bookmarkedStories);
    _persist();
    notifyListeners();
  }

  void clearAllSaved() {
    favorites.clear();
    bookmarkedCharacters.clear();
    bookmarkedStories.clear();
    OfflineLibrary.clear();
    _persist();
    notifyListeners();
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
  }

  void setNotificationsEnabled(bool value) {
    notificationsEnabled = value;
    _persist();
    notifyListeners();
  }

  void setCompactCards(bool value) {
    compactCards = value;
    _persist();
    notifyListeners();
  }

  void setFontScale(double value) {
    fontScale = value.clamp(0.85, 1.35);
    _persist();
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    _persist();
    notifyListeners();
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

  void recordQuizResult(String category, int score, int total) {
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
