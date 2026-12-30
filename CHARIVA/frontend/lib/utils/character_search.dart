import '../models/character.dart';
import '../data/character_lore.dart';

String _normalise(String input) {
  return input.toLowerCase().replaceAll(RegExp(r"[^a-z0-9\u0900-\u097F\s]"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

int _scoreCharacter(StoryCharacter c, List<String> tokens) {
  final lore = loreFor(c);
  final name = _normalise(c.name);
  final origin = _normalise(c.origin);
  final traits = _normalise(c.traits);
  final story = _normalise(c.story);
  final desc = _normalise('${c.description} ${c.background}');
  final meta = _normalise('${c.category} ${c.era}');
  final tags = _normalise('${lore.keywords.join(' ')} ${lore.symbols.join(' ')} ${lore.culturalSignificance}');

  var total = 0;
  for (final t in tokens) {
    var best = 0;
    if (name == t) {
      best = 20;
    } else if (name.startsWith(t)) {
      best = 15;
    } else if (name.contains(t)) {
      best = 11;
    }
    var fieldScore = 0;
    if (origin.contains(t)) fieldScore += 6;
    if (traits.contains(t)) fieldScore += 5;
    if (tags.contains(t)) fieldScore += 5;
    if (story.contains(t)) fieldScore += 4;
    if (desc.contains(t)) fieldScore += 2;
    if (meta.contains(t)) fieldScore += 3;
    final combined = best + fieldScore;
    if (combined == 0) return 0;
    total += combined;
  }
  return total;
}

List<StoryCharacter> searchCharacters(String query, {List<StoryCharacter>? pool}) {
  final all = pool ?? characters;
  final clean = _normalise(query);
  if (clean.isEmpty) return List<StoryCharacter>.of(all);
  final tokens = clean.split(' ').where((t) => t.isNotEmpty).toList();
  if (tokens.isEmpty) return List<StoryCharacter>.of(all);

  final scored = <MapEntry<StoryCharacter, int>>[];
  for (final c in all) {
    final score = _scoreCharacter(c, tokens);
    if (score > 0) scored.add(MapEntry(c, score));
  }
  scored.sort((a, b) {
    final s = b.value.compareTo(a.value);
    return s != 0 ? s : a.key.name.compareTo(b.key.name);
  });
  return scored.map((e) => e.key).toList();
}
