import 'package:flutter/foundation.dart';

class ConnectivityService extends ChangeNotifier {
  ConnectivityService._();

  static final ConnectivityService instance = ConnectivityService._();

  bool _online = true;
  bool _manualOffline = false;

  bool get isOnline => _online && !_manualOffline;
  bool get manualOffline => _manualOffline;

  void setOnline(bool value) {
    if (_online == value) return;
    _online = value;
    notifyListeners();
  }

  void setManualOffline(bool value) {
    if (_manualOffline == value) return;
    _manualOffline = value;
    notifyListeners();
  }

  void reset() {
    _online = true;
    _manualOffline = false;
    notifyListeners();
  }
}
