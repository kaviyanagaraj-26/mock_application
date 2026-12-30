import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  bool isGuest = true;
  String guestName = 'Guest';
  final Set<String> favorites = {};
  final List<String> recentIds = ['2', '1', '3'];

  void continueAsGuest() {
    isGuest = true;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }

  void markViewed(String id) {
    recentIds.remove(id);
    recentIds.insert(0, id);
    if (recentIds.length > 10) recentIds.removeLast();
    notifyListeners();
  }
}

