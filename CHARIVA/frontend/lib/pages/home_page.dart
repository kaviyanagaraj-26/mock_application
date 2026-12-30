import 'package:flutter/material.dart';
import '../models/character.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  final Set<String> favorites = {};
  int selectedIndex = 0;

  void toggleFav(String id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = characters.where((c) {
      final q = query.toLowerCase();
      final match = c.name.toLowerCase().contains(q) ||
          c.origin.toLowerCase().contains(q) ||
          c.traits.toLowerCase().contains(q);
      return selectedIndex == 1 ? match && favorites.contains(c.id) : match;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 640;
        final railExtended = constraints.maxWidth >= 1024;

        final bodyContent = SafeArea(
          child: Column(
            children: [
              _Header(onSearch: (v) => setState(() => query = v)),
              Padding(
                padding: EdgeInsets.fromLTRB(wide ? 24 : 16, 16, wide ? 24 : 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedIndex == 0 ? 'Explore Characters' : 'Your Favorites',
                        style: TextStyle(
                          fontSize: wide ? 24 : 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF3B1F1A),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('${filtered.length} stories',
                        style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('📜', style: TextStyle(fontSize: 56)),
                            const SizedBox(height: 12),
                            Text(
                              selectedIndex == 1 ? 'No favorites yet' : 'No characters found',
                              style: const TextStyle(fontSize: 16, color: Colors.black54),
                            ),
                          ],
                        ),
                      )
                    : _ResponsiveCharacterList(
                        items: filtered,
                        favorites: favorites,
                        onToggleFav: toggleFav,
                        onOpen: (c) async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPage(
                                character: c,
                                isFavorite: favorites.contains(c.id),
                                onToggleFavorite: () => toggleFav(c.id),
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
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
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('CHARIVA',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: wide ? 2.5 : 1.5,
                        fontSize: wide ? 22 : 20)),
                const Text('Traditional Story Characters',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'About',
                icon: const Icon(Icons.info_outline),
                onPressed: () => showAboutDialog(
                  context: context,
                  applicationName: 'CHARIVA',
                  applicationVersion: '1.0.0',
                  applicationLegalese:
                      'Discover traditional story characters from around the world.',
                ),
              )
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      backgroundColor: Colors.white,
                      extended: railExtended,
                      selectedIndex: selectedIndex,
                      onDestinationSelected: (i) => setState(() => selectedIndex = i),
                      labelType: railExtended
                          ? NavigationRailLabelType.none
                          : NavigationRailLabelType.selected,
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.auto_stories_outlined),
                          selectedIcon: Icon(Icons.auto_stories),
                          label: Text('Stories'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.favorite_outline),
                          selectedIcon: Icon(Icons.favorite),
                          label: Text('Favorites'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: bodyContent),
                  ],
                )
              : bodyContent,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (i) => setState(() => selectedIndex = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories),
                      label: 'Stories',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: 'Favorites',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final ValueChanged<String> onSearch;
  const _Header({required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: TextField(
            onChanged: onSearch,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search characters, origins...',
              prefixIcon: const Icon(Icons.search),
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
    );
  }
}

class _ResponsiveCharacterList extends StatelessWidget {
  final List<StoryCharacter> items;
  final Set<String> favorites;
  final void Function(String id) onToggleFav;
  final Future<void> Function(StoryCharacter c) onOpen;

  const _ResponsiveCharacterList({
    required this.items,
    required this.favorites,
    required this.onToggleFav,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final cols = w >= 1100 ? 3 : (w >= 680 ? 2 : 1);
        final pad = w >= 680 ? 24.0 : 16.0;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: cols == 1
                ? ListView.separated(
                    padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CharacterTile(
                      character: items[i],
                      fav: favorites.contains(items[i].id),
                      onToggleFav: () => onToggleFav(items[i].id),
                      onTap: () => onOpen(items[i]),
                    ),
                  )
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 196,
                    ),
                    itemBuilder: (_, i) => _CharacterTile(
                      character: items[i],
                      fav: favorites.contains(items[i].id),
                      onToggleFav: () => onToggleFav(items[i].id),
                      onTap: () => onOpen(items[i]),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _CharacterTile extends StatelessWidget {
  final StoryCharacter character;
  final bool fav;
  final VoidCallback onToggleFav;
  final VoidCallback onTap;

  const _CharacterTile({
    required this.character,
    required this.fav,
    required this.onToggleFav,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = character;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(
            builder: (context, box) {
              final compactTile = box.maxWidth < 330;
              final avatarSize = compactTile ? 56.0 : 68.0;
              final emojiSize = compactTile ? 28.0 : 34.0;
              return Row(
                children: [
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      color: c.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(c.imageEmoji, style: TextStyle(fontSize: emojiSize)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.name,
                                style: TextStyle(
                                  fontSize: compactTile ? 15 : 17,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                              onPressed: onToggleFav,
                              icon: Icon(
                                fav ? Icons.favorite : Icons.favorite_border,
                                size: 20,
                                color: fav ? Colors.red : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          c.origin,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Flexible(
                          child: Text(
                            c.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
