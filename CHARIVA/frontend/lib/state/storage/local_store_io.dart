import 'dart:convert';
import 'dart:io';

class LocalStore {
  static final String _isolateTag = '${DateTime.now().microsecondsSinceEpoch}_${identityHashCode(LocalStore)}';

  static File get _file => File('${Directory.systemTemp.path}${Platform.pathSeparator}chariva_offline_store_$_isolateTag.json');

  static Map<String, dynamic> _all() {
    try {
      if (!_file.existsSync()) return {};
      final raw = _file.readAsStringSync();
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  static String? read(String key) {
    final v = _all()[key];
    return v is String ? v : null;
  }

  static void write(String key, String value) {
    try {
      final all = _all();
      all[key] = value;
      _file.writeAsStringSync(jsonEncode(all));
    } catch (_) {}
  }
}
