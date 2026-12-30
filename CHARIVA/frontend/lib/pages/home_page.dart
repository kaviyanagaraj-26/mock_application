import 'package:flutter/material.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import '../utils/character_search.dart';
import '../utils/category_filters.dart';
import 'detail_page.dart';
import 'saved_collection_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _app = AppState.instance;
  final TextEditingController _searchController = TextEditingController();
  String query = '';
  String selectedCategory = 'All';
  String selectedClassification = 'All';
  String selectedRegion = 'All';
  int selectedIndex = 0;

  bool get hasActiveFilters =>
      selectedCategory != 'All' || selectedClassification != 'All' || selectedRegion != 'All';

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      query = '';
      selectedCategory = 'All';
      selectedClassification = 'All';
      selectedRegion = 'All';
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setQuery(String value) {
    if (_searchController.text != value) {
      _searchController.value = TextEditingValue(text: value, selection: TextSelection.collapsed(offset: value.length));
    }
    setState(() => query = value);
  }

  List<String> get categories {
    final set = <String>{'All', ...characters.map((c) => c.category)};
    return set.toList();
  }

  void _selectTab(int i) {
    _searchController.clear();
    setState(() {
      selectedIndex = i;
      query = '';
      selectedCategory = 'All';
      selectedClassification = 'All';
      selectedRegion = 'All';
    });
  }

  List<StoryCharacter> get filtered {
    final pool = selectedIndex == 2
        ? characters.where((c) => _app.favorites.contains(c.id)).toList()
        : characters;
    return filterByTaxonomy(
      category: selectedCategory,
      classification: selectedClassification,
      region: selectedRegion,
      query: query,
      pool: pool,
    );
  }

  List<StoryCharacter> get searchResults => searchCharacters(query);

  void openCharacter(StoryCharacter c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          character: c,
          isFavorite: _app.favorites.contains(c.id),
          onToggleFavorite: () => _app.toggleFavorite(c.id),
        ),
      ),
    ).then((_) { if (mounted) setState(() {}); });
  }

  void _showQuiz(BuildContext context) {
    final qs = characters.take(3).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Culture Quiz', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              for (final c in qs)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(c.imageEmoji, style: const TextStyle(fontSize: 28)),
                  title: Text('Which tradition does ${c.name} belong to?'),
                  subtitle: Text(c.origin, style: TextStyle(color: c.color, fontWeight: FontWeight.w600)),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 640;
            final railExtended = c.maxWidth >= 1024;
            final titles = ['Dashboard', 'Explore Stories', 'Saved Collection'];

            final content = SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        titles[selectedIndex],
                        style: TextStyle(
                          fontSize: wide ? 24 : 20,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF3B1F1A),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: TextField(
                          key: const Key('characterSearchField'),
                          controller: _searchController,
                          onChanged: _setQuery,
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search by name, origin, story or keyword...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(tooltip: 'Clear search', icon: const Icon(Icons.clear), onPressed: () => _setQuery(''))
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(color: Color(0xFFEADFD8)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: selectedIndex == 2
                        ? SavedCollectionPage(embedded: true, onExplore: () => _selectTab(1))
                        : (selectedIndex == 0 && query.trim().isEmpty ? _buildDashboard(wide) : _buildResultsView(wide)),
                  ),
                ],
              ),
            );

            return Scaffold(
              backgroundColor: const Color(0xFFFFF8F3),
              appBar: AppBar(
                backgroundColor: const Color(0xFF8B3A2E),
                foregroundColor: Colors.white,
                titleSpacing: 16,
                title: const Row(
                  children: [
                    Icon(Icons.local_fire_department, color: Color(0xFFD9A441), size: 24),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('CHARIVA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 19)),
                          Text('Traditional Story Characters', style: TextStyle(fontSize: 11, color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: 'Saved collection',
                    icon: const Icon(Icons.collections_bookmark_outlined),
                    onPressed: () => _selectTab(2),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Chip(
                      avatar: const CircleAvatar(backgroundColor: Color(0xFFD9A441), child: Text('G', style: TextStyle(fontSize: 12, color: Colors.white))),
                      label: Text(_app.isGuest ? 'Guest' : 'User', style: const TextStyle(fontSize: 12)),
                      backgroundColor: Colors.white.withValues(alpha: 0.15),
                      labelStyle: const TextStyle(color: Colors.white),
                      side: BorderSide.none,
                    ),
                  ),
                ],
              ),
              body: wide
                  ? Row(
                      children: [
                        NavigationRail(
                          backgroundColor: Colors.white,
                          extended: railExtended,
                          selectedIndex: selectedIndex,
                          onDestinationSelected: _selectTab,
                          labelType: railExtended ? NavigationRailLabelType.none : NavigationRailLabelType.selected,
                          destinations: const [
                            NavigationRailDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: Text('Dashboard')),
                            NavigationRailDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: Text('Stories')),
                            NavigationRailDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.collections_bookmark), label: Text('Saved')),
                          ],
                        ),
                        const VerticalDivider(width: 1, thickness: 1),
                        Expanded(child: content),
                      ],
                    )
                  : content,
              bottomNavigationBar: wide
                  ? null
                  : NavigationBar(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: (i) => setState(() { selectedIndex = i; query = ''; }),
                      destinations: const [
                        NavigationDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: 'Dashboard'),
                        NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: 'Stories'),
                        NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.collections_bookmark), label: 'Saved'),
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildDashboard(bool wide) {
    final featured = characters.take(6).toList();
    final recent = _app.recentIds
        .map((id) { for (final c in characters) { if (c.id == id) return c; } return null; })
        .whereType<StoryCharacter>()
        .toList();
    final pad = wide ? 24.0 : 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 4, pad, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(wide ? 24 : 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF8B3A2E), Color(0xFFC96A2B)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Namaste, Guest', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('Discover ${characters.length} legendary characters and their timeless stories.',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _SectionTitle(title: 'Quick Navigation'),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (_, box) {
                  final cols = box.maxWidth < 360 ? 2 : (box.maxWidth < 760 ? 2 : 4);
                  final items = [
                    ('Mythology', Icons.temple_hindu, const Color(0xFFD97706), 'Mythology'),
                    ('Epics', Icons.bolt, const Color(0xFFDC2626), 'Epics'),
                    ('Folklore', Icons.auto_stories, const Color(0xFF7C3AED), 'Folklore'),
                    ('Quizzes', Icons.psychology, const Color(0xFF0E7C7B), 'Quiz'),
                  ];
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 86,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final (label, icon, color, key) = items[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          if (key == 'Quiz') {
                            _showQuiz(context);
                          } else {
                            _searchController.clear();
                            setState(() {
                              selectedCategory = characters.any((c) => c.category == key) ? key : 'All';
                              selectedIndex = 1;
                              query = '';
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: color.withValues(alpha: 0.25)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(icon, color: color, size: 24),
                              const SizedBox(height: 8),
                              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: color)),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              const _SectionTitle(title: 'Categories'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: mainCategoryFilters.map((cat) {
                  final sel = cat == selectedCategory;
                  return ChoiceChip(
                    label: Text('${categoryLabel(cat)} (${countInCategory(cat)})', style: TextStyle(color: sel ? Colors.white : const Color(0xFF3B1F1A), fontWeight: FontWeight.w600, fontSize: 12)),
                    selected: sel,
                    onSelected: (_) => setState(() {
                      selectedCategory = cat;
                      selectedClassification = 'All';
                      selectedRegion = 'All';
                      if (cat != 'All') selectedIndex = 1;
                    }),
                    selectedColor: const Color(0xFF8B3A2E),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Cultural Classification', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF3B1F1A))),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: culturalClassifications.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cl = culturalClassifications[i];
                    final sel = selectedClassification == cl;
                    return ChoiceChip(
                      label: Text(cl, style: TextStyle(fontSize: 12, color: sel ? Colors.white : const Color(0xFF3B1F1A))),
                      selected: sel,
                      selectedColor: const Color(0xFF0E7C7B),
                      onSelected: (_) => setState(() {
                        selectedClassification = cl;
                        if (cl != 'All') selectedIndex = 1;
                      }),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              const _SectionTitle(title: 'Featured Characters'),
              const SizedBox(height: 12),
              SizedBox(
                height: 186,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: featured.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final c = featured[i];
                    return GestureDetector(
                      onTap: () => openCharacter(c),
                      child: Container(
                        width: 156,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [c.color, c.color.withValues(alpha: 0.75)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: c.color.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 58, width: 58,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(imageAssetFor(c.id), fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => FittedBox(fit: BoxFit.contain, child: Text(c.imageEmoji))),
                              ),
                            ),
                            const Spacer(),
                            Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                            Flexible(child: Text(c.origin, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.2))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Recently Viewed Stories'),
              const SizedBox(height: 10),
              if (recent.isEmpty)
                const Text('Stories you open will appear here.', style: TextStyle(color: Colors.black54))
              else
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recent.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final c = recent[i];
                      return InkWell(
                        onTap: () => openCharacter(c),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 280,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFEFE3D8)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52, height: 52,
                                decoration: BoxDecoration(color: c.color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                                alignment: Alignment.center,
                                child: Text(c.imageEmoji, style: const TextStyle(fontSize: 26)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                    const SizedBox(height: 3),
                                    Text(c.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54, height: 1.25)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Explore All Characters'),
              const SizedBox(height: 12),
              _buildGridItems(characters.take(8).toList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultsView(bool wide) {
    final hasSearch = query.trim().isNotEmpty;
    final items = hasSearch && selectedIndex == 0 ? searchResults : filtered;
    final pad = wide ? 24.0 : 16.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedIndex != 0) _buildTaxonomyFilters(),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 6, pad, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                hasSearch
                    ? '${items.length} ${items.length == 1 ? 'result' : 'results'} for "${query.trim()}"'
                    : '${items.length} ${items.length == 1 ? 'character' : 'characters'}${selectedCategory != 'All' ? ' in $selectedCategory' : ''}',
                key: const Key('searchResultCount'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF3B1F1A)),
              ),
              if (hasSearch)
                ActionChip(
                  label: const Text('Clear search', style: TextStyle(fontSize: 11)),
                  onPressed: () => _setQuery(''),
                ),
              if (hasActiveFilters)
                ActionChip(
                  label: const Text('Reset filters', style: TextStyle(fontSize: 11)),
                  onPressed: _resetFilters,
                ),
            ],
          ),
        ),
        if (hasSearch)
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 2, pad, 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: ['Hanuman', 'Wisdom', 'Maharashtra', 'Trickster', 'Flute'].map((s) {
                return InkWell(
                  onTap: () => _setQuery(s),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF8B3A2E).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                    child: Text(s, style: const TextStyle(fontSize: 11, color: Color(0xFF8B3A2E), fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ),
          ),
        Expanded(
          child: items.isEmpty
              ? _buildEmptySearch(hasSearch)
              : _buildCharacterGrid(items, wide, emptyLabel: selectedIndex == 2 ? 'No favourites yet' : 'No stories found'),
        ),
      ],
    );
  }

  Widget _buildTaxonomyFilters() {
    Widget row(String label, List<String> values, String current, ValueChanged<String> onTap,
        {bool counts = false, Color activeColor = const Color(0xFF8B3A2E)}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(width: 66, child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54))),
            Expanded(
              child: SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final v = values[i];
                    final sel = v == current;
                    return ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      label: Text(counts ? '${categoryLabel(v)} (${countInCategory(v)})' : categoryLabel(v),
                          style: TextStyle(fontSize: 11.5, color: sel ? Colors.white : const Color(0xFF3B1F1A))),
                      selected: sel,
                      selectedColor: activeColor,
                      onSelected: (_) => onTap(v),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Column(
        children: [
          row('Category', mainCategoryFilters, selectedCategory, (v) => setState(() => selectedCategory = v), counts: true),
          row('Class', culturalClassifications, selectedClassification, (v) => setState(() => selectedClassification = v), activeColor: const Color(0xFF0E7C7B)),
          row('Region', regionFilters, selectedRegion, (v) => setState(() => selectedRegion = v), activeColor: const Color(0xFFD97706)),
        ],
      ),
    );
  }

  Widget _buildEmptySearch(bool hasSearch) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48, color: Color(0xFF8B3A2E)),
            const SizedBox(height: 12),
            Text(
              hasSearch ? 'No characters found for "${query.trim()}"' : (hasActiveFilters && selectedIndex != 2 ? 'No characters match the selected filters' : 'No favourites yet'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (hasSearch) ...[
              const SizedBox(height: 8),
              const Text(
                'Try a character name (Hanuman), origin (Maharashtra), story detail (peach) or keyword (wisdom).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: hasSearch ? () => _setQuery('') : _resetFilters,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(hasSearch ? 'Clear Search' : 'Reset Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterGrid(List<StoryCharacter> items, bool wide, {required String emptyLabel}) {
    if (items.isEmpty) {
      return Center(child: Text(emptyLabel, style: const TextStyle(color: Colors.black54, fontSize: 16)));
    }
    return LayoutBuilder(
      builder: (_, c) {
        final cols = c.maxWidth >= 1100 ? 3 : (c.maxWidth >= 680 ? 2 : 1);
        final pad = c.maxWidth >= 680 ? 24.0 : 16.0;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: 14,
                mainAxisSpacing: 12,
                mainAxisExtent: cols == 1 ? 146 : 164,
              ),
              itemCount: items.length,
              itemBuilder: (_, i) => _CharacterCard(
                character: items[i],
                fav: _app.favorites.contains(items[i].id),
                onFav: () => _app.toggleFavorite(items[i].id),
                onTap: () => openCharacter(items[i]),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridItems(List<StoryCharacter> items) {
    return LayoutBuilder(
      builder: (_, c) {
        final cols = c.maxWidth >= 960 ? 3 : (c.maxWidth >= 620 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 156,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => _CharacterCard(
            character: items[i],
            fav: _app.favorites.contains(items[i].id),
            onFav: () => _app.toggleFavorite(items[i].id),
            onTap: () => openCharacter(items[i]),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF8B3A2E), borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 8),
        Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A)))),
      ],
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final StoryCharacter character;
  final bool fav;
  final VoidCallback onFav;
  final VoidCallback onTap;
  const _CharacterCard({required this.character, required this.fav, required this.onFav, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = character;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(imageAssetFor(c.id), width: 62, height: 62, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 62, height: 62,
                    color: c.color.withValues(alpha: 0.14),
                    alignment: Alignment.center,
                    child: Text(c.imageEmoji, style: const TextStyle(fontSize: 32)),
                  )),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                        Tooltip(
                          message: AppState.instance.isCharacterBookmarked(c.id) ? 'Remove bookmark' : 'Bookmark character',
                          child: InkWell(
                            onTap: () => AppState.instance.toggleBookmarkCharacter(c.id),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                AppState.instance.isCharacterBookmarked(c.id) ? Icons.bookmark : Icons.bookmark_border,
                                size: 19,
                                color: AppState.instance.isCharacterBookmarked(c.id) ? const Color(0xFF8B3A2E) : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        Tooltip(
                          message: fav ? 'Remove favourite' : 'Add favourite',
                          child: InkWell(
                            onTap: onFav,
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 20, color: fav ? Colors.red : Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Flexible(child: Text(c.origin, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.color, fontWeight: FontWeight.w600, fontSize: 12))),
                    const SizedBox(height: 4),
                    Flexible(child: Text(c.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.3))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


