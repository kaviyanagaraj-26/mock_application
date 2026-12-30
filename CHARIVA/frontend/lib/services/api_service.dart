import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  ApiService({http.Client? client, String? baseUrl, Duration? timeout})
      : client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? defaultBaseUrl()).trim(),
        timeout = timeout ?? const Duration(seconds: 6);

  final http.Client client;
  final Duration timeout;
  String _baseUrl;

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    final cleaned = value.trim();
    _baseUrl = cleaned.isEmpty ? defaultBaseUrl() : cleaned;
  }

  static String defaultBaseUrl() {
    const fromEnv = String.fromEnvironment('CHARIVA_API_URL', defaultValue: '');
    if (fromEnv.trim().isNotEmpty) return fromEnv.trim();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8081';
    }
    return 'http://127.0.0.1:8081';
  }

  static String resolveBaseUrl(String? override) {
    final o = (override ?? '').trim();
    if (o.isEmpty) return defaultBaseUrl();
    return o.endsWith('/') ? o.substring(0, o.length - 1) : o;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root$path').replace(
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
  }

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  dynamic _decode(http.Response res) {
    final text = utf8.decode(res.bodyBytes, allowMalformed: true);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (text.trim().isEmpty) return const <String, dynamic>{};
      return jsonDecode(text);
    }
    throw ApiException(res.statusCode, text);
  }

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final res = await client.get(_uri(path, query), headers: _headers).timeout(timeout);
    return _decode(res);
  }

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final uri = _uri(path);
    final encoded = body == null ? null : jsonEncode(body);
    late final http.Response res;
    switch (method) {
      case 'POST':
        res = await client.post(uri, headers: _headers, body: encoded).timeout(timeout);
        break;
      case 'PUT':
        res = await client.put(uri, headers: _headers, body: encoded).timeout(timeout);
        break;
      case 'PATCH':
        res = await client.patch(uri, headers: _headers, body: encoded).timeout(timeout);
        break;
      case 'DELETE':
        res = await client.delete(uri, headers: _headers).timeout(timeout);
        break;
      default:
        throw ArgumentError('Unsupported HTTP method $method');
    }
    return _decode(res);
  }

  Future<Map<String, dynamic>> getHealth() async {
    final data = await _get('/api/health');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getCharacters({String search = '', String origin = ''}) async {
    final q = <String, String>{};
    if (search.isNotEmpty) q['search'] = search;
    if (origin.isNotEmpty) q['origin'] = origin;
    final data = await _get('/api/characters', q);
    return (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>?> getCharacter(int id) async {
    try {
      final data = await _get('/api/characters/$id');
      return data is Map ? Map<String, dynamic>.from(data) : null;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createCharacter(Map<String, dynamic> payload) async {
    final data = await _send('POST', '/api/characters', payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getStories({String characterId = ''}) async {
    final q = <String, String>{};
    if (characterId.isNotEmpty) q['characterId'] = characterId;
    final data = await _get('/api/stories', q);
    return (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createStory(Map<String, dynamic> payload) async {
    final data = await _send('POST', '/api/stories', payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<int>> getFavouriteIds() async {
    final data = await _get('/api/favourites');
    return (data as List).map((e) {
      if (e is Map) return (e['characterId'] as num).toInt();
      return (e as num).toInt();
    }).toList();
  }

  Future<Map<String, dynamic>> addFavourite(int backendCharacterId) async {
    final data = await _send('POST', '/api/favourites', {'characterId': backendCharacterId});
    return Map<String, dynamic>.from(data as Map);
  }

  Future<bool> removeFavourite(int backendCharacterId) async {
    try {
      await _send('DELETE', '/api/favourites/$backendCharacterId');
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getBookmarks() async {
    final data = await _get('/api/bookmarks');
    return (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createBookmark({
    required String type,
    required int itemId,
    required String note,
  }) async {
    final data = await _send('POST', '/api/bookmarks', {
      'type': type,
      'itemId': itemId,
      'note': note,
    });
    return Map<String, dynamic>.from(data as Map);
  }

  Future<bool> updateBookmark(int rowId, Map<String, dynamic> fields) async {
    try {
      await _send('PUT', '/api/bookmarks/$rowId', fields);
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  Future<bool> deleteBookmark(int rowId) async {
    try {
      await _send('DELETE', '/api/bookmarks/$rowId');
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return false;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPreferences() async {
    final data = await _get('/api/preferences');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> prefs) async {
    final data = await _send('PUT', '/api/preferences', prefs);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getQuizzes() async {
    final data = await _get('/api/quizzes');
    return (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createQuiz({
    required String title,
    required List<Map<String, dynamic>> questions,
    int characterId = 0,
  }) async {
    final data = await _send('POST', '/api/quizzes', {
      'title': title,
      'characterId': characterId,
      'questions': questions,
    });
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> submitQuiz(int quizId, List<int> answers) async {
    final data = await _send('POST', '/api/quizzes/$quizId/submit', {'answers': answers});
    return Map<String, dynamic>.from(data as Map);
  }

  Future<List<Map<String, dynamic>>> getQuizScores() async {
    final data = await _get('/api/quiz-scores');
    return (data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  void dispose() {
    client.close();
  }
}
