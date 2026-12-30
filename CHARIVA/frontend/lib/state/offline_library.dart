import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/character.dart';
import 'storage/local_store.dart';

/// Offline-first snapshot library for saved characters, stories, favourites and bookmarks.
class OfflineLibrary {
  static const String storageKey = 'chariva_offline_library_v1';
  static Map<String, dynamic>? _memory;

  static Map<String, dynamic> _readAll() {
    if (_memory != null) return _memory!;
    try {
      final raw = LocalStore.read(storageKey);
      if (raw != null && raw.isNotEmpty) {
        _memory = Map<String, dynamic>.from(jsonDecode(raw) as Map);
        return _memory!;
      }
    } catch (_) {}
    _memory = <String, dynamic>{'snapshots': <String, dynamic>{}};
    return _memory!;
  }

  static void _writeAll(Map<String, dynamic> data) {
    data['updatedAt'] = DateTime.now().toIso8601String();
    _memory = data;
    LocalStore.write(storageKey, jsonEncode(data));
  }

  static void debugResetMemory() {
    _memory = null;
  }

  static String? get lastUpdatedIso => _readAll()['updatedAt'] as String?;

  static StoryCharacter? resolve(String id) {
    final snap = getSnapshot(id);
    if (snap != null) return snap;
    for (final c in allCharacters) {
      if (c.id == id) return c;
    }
    return null;
  }

  static Map<String, dynamic> snapshotToJson(StoryCharacter c) => {
        'id': c.id,
        'name': c.name,
        'origin': c.origin,
        'era': c.era,
        'category': c.category,
        'emoji': c.imageEmoji,
        'description': c.description,
        'background': c.background,
        'story': c.story,
        'traits': c.traits,
        'color': c.color.toARGB32().toRadixString(16).padLeft(8, '0'),
      };

  static StoryCharacter snapshotFromJson(Map<String, dynamic> m) {
    final hex = (m['color'] as String? ?? 'ff8b3a2e').replaceAll('#', '');
    final colorVal = int.tryParse(hex, radix: 16) ?? 0xFF8B3A2E;
    return StoryCharacter(
      id: m['id'].toString(),
      name: m['name']?.toString() ?? '',
      origin: m['origin']?.toString() ?? '',
      era: m['era']?.toString() ?? '',
      imageEmoji: m['emoji']?.toString() ?? '',
      description: m['description']?.toString() ?? '',
      background: m['background']?.toString() ?? '',
      story: m['story']?.toString() ?? '',
      traits: m['traits']?.toString() ?? '',
      category: m['category']?.toString() ?? 'World',
      color: Color.fromARGB(
        (colorVal >> 24) & 0xFF,
        (colorVal >> 16) & 0xFF,
        (colorVal >> 8) & 0xFF,
        colorVal & 0xFF,
      ),
    );
  }

  static void cacheCharacter(StoryCharacter c) {
    final data = Map<String, dynamic>.from(_readAll());
    final snaps = Map<String, dynamic>.from(data['snapshots'] as Map? ?? {});
    snaps[c.id] = snapshotToJson(c);
    data['snapshots'] = snaps;
    _writeAll(data);
  }

  static StoryCharacter? getSnapshot(String id) {
    final snaps = _readAll()['snapshots'] as Map? ?? {};
    final m = snaps[id];
    if (m is Map) return snapshotFromJson(Map<String, dynamic>.from(m));
    return null;
  }

  static int get cachedCount => (_readAll()['snapshots'] as Map? ?? {}).length;

  static void syncSavedIds({
    required Set<String> favorites,
    required Set<String> characters,
    required Set<String> stories,
  }) {
    final allIds = <String>{...favorites, ...characters, ...stories};
    final data = Map<String, dynamic>.from(_readAll());
    final snaps = Map<String, dynamic>.from(data['snapshots'] as Map? ?? {});
    snaps.removeWhere((k, _) => !allIds.contains(k));
    for (final id in allIds) {
      for (final c in allCharacters) {
        if (c.id == id) {
          snaps[id] = snapshotToJson(c);
          break;
        }
      }
    }
    data['snapshots'] = snaps;
    _writeAll(data);
  }

  static void clear() {
    final empty = <String, dynamic>{'snapshots': <String, dynamic>{}};
    _writeAll(empty);
  }
}
