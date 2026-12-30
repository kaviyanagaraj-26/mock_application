class LocalStore {
  static final Map<String, String> _data = {};
  static String? read(String key) => _data[key];
  static void write(String key, String value) {
    _data[key] = value;
  }
}
