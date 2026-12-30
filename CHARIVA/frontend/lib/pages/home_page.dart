import 'package:flutter/material.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _app = AppState.instance;
  String query = '';
  String selectedCategory = 'All';
  int selectedIndex = 0;

  List<String> get categories {
    final set = <String>{'All', ...characters.map((c) => c.category)};
    return set.toList();
  }

  List<StoryCharacter> get filtered {
    return characters.where((c) {
      final q = query.toLowerCase();
      final matchQ = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.origin.toLowerCase().contains(q) ||
          c.traits.toLowerCase().contains(q);
      final matchCat = selectedCategory == 'All' || c.category == selectedCategory;
      if (selectedIndex == 2) return matchQ && _app.favorites.contains(c.id);
      return matchQ && matchCat;
    }).toList();
  }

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
            final titles = ['Dashboard', 'Explore Stories', 'My Favourites'];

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
                          onChanged: (v) => setState(() => query = v),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search characters, origins, legends...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isNotEmpty
                                ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => query = ''))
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
                    child: selectedIndex == 0
                        ? _buildDashboard(wide)
                        : _buildCharacterGrid(filtered, wide, emptyLabel: selectedIndex == 2 ? 'No favourites yet' : 'No stories found'),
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
                          onDestinationSelected: (i) => setState(() { selectedIndex = i; query = ''; }),
                          labelType: railExtended ? NavigationRailLabelType.none : NavigationRailLabelType.selected,
                          destinations: const [
                            NavigationRailDestination(icon: Icon(Icons.space_dashboard_outlined), selectedIcon: Icon(Icons.space_dashboard), label: Text('Dashboard')),
                            NavigationRailDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: Text('Stories')),
                            NavigationRailDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: Text('Favourites')),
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
                        NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favourites'),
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
                children: categories.map((cat) {
                  final sel = cat == selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: sel,
                    onSelected: (_) => setState(() {
                      selectedCategory = cat;
                      if (cat != 'All') selectedIndex = 1;
                    }),
                    selectedColor: const Color(0xFF8B3A2E),
                    labelStyle: TextStyle(color: sel ? Colors.white : const Color(0xFF3B1F1A), fontWeight: FontWeight.w600, fontSize: 12),
                  );
                }).toList(),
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
                        GestureDetector(
                          onTap: onFav,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 20, color: fav ? Colors.red : Colors.grey),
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


