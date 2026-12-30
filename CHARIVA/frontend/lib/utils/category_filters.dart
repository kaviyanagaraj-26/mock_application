import '../models/character.dart';
import 'character_search.dart';

const mainCategoryFilters = <String>['All', 'Mythology', 'Folklore', 'Epics', 'Regional', 'World'];

String categoryLabel(String category) {
  switch (category) {
    case 'Regional':
      return 'Regional Traditions';
    case 'All':
      return 'All';
    default:
      return category;
  }
}

const culturalClassifications = <String>[
  'All',
  'Divine & Mythic',
  'Epic Heroes & Warriors',
  'Bhakti & Poet Saints',
  'Wit & Tricksters',
  'Folk Legends & Lore',
];

const regionFilters = <String>[
  'All',
  'Pan-Indian',
  'North India',
  'South India',
  'West India',
  'East India',
  'World',
];

String culturalClassificationOf(StoryCharacter c) {
  final t = '${c.traits} ${c.story}'.toLowerCase();
  final traits = c.traits.toLowerCase();
  if (c.category == 'Mythology') return 'Divine & Mythic';
  if (traits.contains('wit') || traits.contains('trickster') || traits.contains('humour') || traits.contains('satire') || traits.contains('clever')) {
    return 'Wit & Tricksters';
  }
  if (c.category == 'Regional' ||
      t.contains('bhakti') ||
      t.contains('poet') ||
      t.contains('poetry') ||
      traits.contains('devotion') ||
      traits.contains('bhakti')) {
    return 'Bhakti & Poet Saints';
  }
  if (c.category == 'Epics' ||
      t.contains('warrior') ||
      t.contains('battle') ||
      traits.contains('valour') ||
      traits.contains('kingship') ||
      traits.contains('bow') ||
      traits.contains('king')) {
    return 'Epic Heroes & Warriors';
  }
  return 'Folk Legends & Lore';
}

String regionGroupOf(StoryCharacter c) {
  if (c.category == 'World') return 'World';
  final o = c.origin.toLowerCase();
  if (o.contains('tamil') || o.contains('karnataka') || o.contains('andhra') || o.contains('telugu') || o.contains('kerala')) {
    return 'South India';
  }
  if (o.contains('maharashtra') || o.contains('gujarat') || o.contains('rajasthan') || o.contains('marwar')) {
    return 'West India';
  }
  if (o.contains('bengal') || o.contains('bengali') || o.contains('assam') || o.contains('bihar') || o.contains('mithila')) {
    return 'East India';
  }
  if (o.contains('ujjaini') || o.contains('mughal') || o.contains('north indian') || o.contains('punjab') || o.contains('sufi')) {
    return 'North India';
  }
  return 'Pan-Indian';
}

int countInCategory(String category) {
  if (category == 'All') return characters.length;
  return characters.where((c) => c.category == category).length;
}

List<StoryCharacter> filterByTaxonomy({
  String category = 'All',
  String classification = 'All',
  String region = 'All',
  String query = '',
  List<StoryCharacter>? pool,
}) {
  final base = pool ?? characters;
  final searched = query.trim().isEmpty ? base : searchCharacters(query, pool: base);
  return searched.where((c) {
    if (category != 'All' && c.category != category) return false;
    if (classification != 'All' && culturalClassificationOf(c) != classification) return false;
    if (region != 'All' && regionGroupOf(c) != region) return false;
    return true;
  }).toList();
}
