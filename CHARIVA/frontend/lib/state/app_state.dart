import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'storage/local_store.dart';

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

  void _persist() {
    try {
      LocalStore.write(
        _storageKey,
        jsonEncode({
          'favorites': favorites.toList(),
          'bookmarkedCharacters': bookmarkedCharacters.toList(),
          'bookmarkedStories': bookmarkedStories.toList(),
          'recentIds': recentIds,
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
    } catch (_) {}
  }

  void reloadSaved() {
    _loadSaved();
    notifyListeners();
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
    } else {
      favorites.add(id);
    }
    _persist();
    notifyListeners();
  }

  void removeFavorite(String id) {
    favorites.remove(id);
    _persist();
    notifyListeners();
  }

  void toggleBookmarkCharacter(String id) {
    if (bookmarkedCharacters.contains(id)) {
      bookmarkedCharacters.remove(id);
    } else {
      bookmarkedCharacters.add(id);
    }
    _persist();
    notifyListeners();
  }

  void removeBookmarkedCharacter(String id) {
    bookmarkedCharacters.remove(id);
    _persist();
    notifyListeners();
  }

  void toggleBookmarkStory(String id) {
    if (bookmarkedStories.contains(id)) {
      bookmarkedStories.remove(id);
    } else {
      bookmarkedStories.add(id);
    }
    _persist();
    notifyListeners();
  }

  void removeBookmarkedStory(String id) {
    bookmarkedStories.remove(id);
    _persist();
    notifyListeners();
  }

  void clearAllSaved() {
    favorites.clear();
    bookmarkedCharacters.clear();
    bookmarkedStories.clear();
    _persist();
    notifyListeners();
  }

  void markViewed(String id) {
    recentIds.remove(id);
    recentIds.insert(0, id);
    if (recentIds.length > 10) recentIds.removeLast();
    _persist();
    notifyListeners();
  }
}
