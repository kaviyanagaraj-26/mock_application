import 'package:flutter/material.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import '../utils/character_search.dart';
import '../utils/category_filters.dart';
import '../theme/indian_theme.dart';
import '../widgets/cultural_art.dart';
import 'detail_page.dart';
import 'saved_collection_page.dart';
import 'quiz_page.dart';
import 'profile_settings_page.dart';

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
      CulturalPageRoute(
        page: DetailPage(
          character: c,
          isFavorite: _app.favorites.contains(c.id),
          onToggleFavorite: () => _app.toggleFavorite(c.id),
        ),
      ),
    ).then((_) { if (mounted) setState(() {}); });
  }

  void _showQuiz(BuildContext context) {
    Navigator.push(
      context,
      CulturalPageRoute(
        page: QuizPage(
          onQuizDetailedResult: (cat, s, t, ans, qs) => _app.recordQuizResult(cat, s, t, answers: ans, asked: qs),
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      CulturalPageRoute(page: const ProfileSettingsPage()),
    ).then((_) {
      if (mounted) setState(() {});
    });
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
                        style: IndianTypography.serif(
                          size: wide ? 24 : 20,
                          weight: FontWeight.w800,
                          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF7EBD9) : IndianColors.tanjoreInk,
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
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                titleSpacing: 16,
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: IndianColors.maroonGradient, begin: Alignment.centerLeft, end: Alignment.centerRight),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(4),
                  child: Container(
                    height: 4,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [IndianColors.turmeric, IndianColors.lightGold, IndianColors.saffron]),
                    ),
                  ),
                ),
                title: Row(
                  children: [
                    SizedBox(
                      width: 30,
                      height: 26,
                      child: CustomPaint(painter: LotusMotifPainter(color: IndianColors.lightGold)),
                    ),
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
                    tooltip: 'Culture Quiz',
                    icon: const Icon(Icons.quiz_outlined),
                    onPressed: () => _showQuiz(context),
                  ),
                  IconButton(
                    tooltip: 'Saved collection',
                    icon: const Icon(Icons.collections_bookmark_outlined),
                    onPressed: () => _selectTab(2),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: _openSettings,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: _openSettings,
                      child: Chip(
                        avatar: CircleAvatar(backgroundColor: const Color(0xFFD9A441), radius: 10, child: Text(_app.guestName.isNotEmpty ? _app.guestName[0].toUpperCase() : 'G', style: const TextStyle(fontSize: 10, color: Colors.white))),
                        label: Text(_app.guestName, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                        labelStyle: const TextStyle(color: Colors.white),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ),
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
              EntranceFade(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: IndianColors.maroonGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: IndianColors.gold.withValues(alpha: 0.65), width: 1.5),
                    boxShadow: [
                      BoxShadow(color: IndianColors.deepMaroon.withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18, child: CustomPaint(painter: ToranPainter())),
                      Stack(
                        children: [
                          Positioned(
                            right: -40,
                            top: -60,
                            child: IgnorePointer(
                              child: SizedBox(
                                width: 240,
                                height: 240,
                                child: CustomPaint(painter: const RangoliPainter(color: Color(0x30F3D99B), petals: 12)),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(wide ? 22 : 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Namaste, ${_app.guestName}', style: IndianTypography.serif(size: 22, color: Colors.white, weight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                Text('Discover ${characters.length} legendary characters and their timeless stories.',
                                    style: const TextStyle(color: Color(0xFFFFE8B3), fontSize: 13, height: 1.4)),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _HeroBadge(icon: Icons.temple_hindu_outlined, label: 'Bharat & World Traditions'),
                                    _HeroBadge(icon: Icons.offline_bolt_outlined, label: 'Offline Ready'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                    return EntranceFade(
                      index: i,
                      child: GestureDetector(
                        onTap: () => openCharacter(c),
                        child: Container(
                          width: 156,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [c.color, IndianColors.deepMaroon.withValues(alpha: 0.92)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: IndianColors.gold.withValues(alpha: 0.55), width: 1.2),
                            boxShadow: [BoxShadow(color: c.color.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 5))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: ArchFrame(
                                  width: 56,
                                  height: 56,
                                  child: Image.asset(imageAssetFor(c.id), fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => ColoredBox(color: c.color, child: const SizedBox.expand())),
                                ),
                              ),
                              const Spacer(),
                              Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: IndianTypography.serif(size: 14, color: Colors.white, weight: FontWeight.w700)),
                              Flexible(child: Text(c.origin, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFE8B3), fontSize: 10.5, height: 1.2))),
                            ],
                          ),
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
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(imageAssetFor(c.id), width: 52, height: 52, fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(width: 52, height: 52, color: c.color.withValues(alpha: 0.2))),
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
                mainAxisExtent: _app.compactCards ? (cols == 1 ? 120 : 130) : (cols == 1 ? 146 : 164),
              ),
              itemCount: items.length,
          itemBuilder: (_, i) => EntranceFade(
            index: i,
            child: _CharacterCard(
              character: items[i],
              fav: _app.favorites.contains(items[i].id),
              onFav: () => _app.toggleFavorite(items[i].id),
              onTap: () => openCharacter(items[i]),
            ),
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

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: IndianColors.gold.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: IndianColors.lightGold),
          const SizedBox(width: 5),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFE8B3), fontSize: 11, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 6,
          height: 22,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [IndianColors.saffron, IndianColors.sindoor], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IndianTypography.serif(size: 18, weight: FontWeight.w800, color: isDark ? const Color(0xFFF7EBD9) : IndianColors.tanjoreInk),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(gradient: LinearGradient(colors: [IndianColors.gold.withValues(alpha: 0.6), IndianColors.gold.withValues(alpha: 0.0)])),
          ),
        ),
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
    final cardColor = Theme.of(context).cardTheme.color ?? IndianColors.ivory;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1.5,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: IndianColors.gold.withValues(alpha: 0.38)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ArchFrame(
                width: 64,
                height: 64,
                borderWidth: 2,
                child: Image.asset(imageAssetFor(c.id), width: 60, height: 60, fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 60, height: 60,
                    color: c.color.withValues(alpha: 0.2),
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
                        Expanded(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: IndianTypography.serif(size: 15.5, color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFF7EBD9) : IndianColors.tanjoreInk, weight: FontWeight.w800))),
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


