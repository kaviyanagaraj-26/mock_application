import 'package:flutter/material.dart';
import '../models/character.dart';
import '../data/character_lore.dart';
import '../state/app_state.dart';

class DetailPage extends StatefulWidget {
  final StoryCharacter character;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const DetailPage({
    super.key,
    required this.character,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final AppState _app = AppState.instance;
  double _storyFontSize = 15.5;
  int _selectedIllustration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _app.markViewed(widget.character.id);
    });
  }

  String get _background {
    final c = widget.character;
    if (c.background.isNotEmpty) return c.background;
    return '${c.name} belongs to ${c.origin} (${c.era}). Passed down through oral storytelling, songs and classical literature, this ${c.category.toLowerCase()} tradition preserves moral values, cultural memory and artistic expression across generations.';
  }

  void _openRelated(StoryCharacter c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          character: c,
          isFavorite: AppState.instance.favorites.contains(c.id),
          onToggleFavorite: () => AppState.instance.toggleFavorite(c.id),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    final lore = loreFor(c);
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final fav = _app.isFavorite(c.id);
        final saved = _app.isCharacterBookmarked(c.id);
        final storySaved = _app.isStoryBookmarked(c.id);
    final related = characters.where((o) => o.id != c.id && o.category == c.category).take(6).toList();
    if (related.length < 6) {
      for (final o in characters) {
        if (o.id != c.id && !related.contains(o)) related.add(o);
        if (related.length >= 6) break;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: wide ? 320 : 250,
                  pinned: true,
                  backgroundColor: c.color,
                  foregroundColor: Colors.white,
                  actions: [
                    IconButton(
                      tooltip: saved ? 'Remove character bookmark' : 'Bookmark character',
                      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                      onPressed: () => _app.toggleBookmarkCharacter(c.id),
                    ),
                    IconButton(
                      tooltip: fav ? 'Remove favourite' : 'Add favourite',
                      icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.pinkAccent : Colors.white),
                      onPressed: () => _app.toggleFavorite(c.id),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [c.color, c.color.withValues(alpha: 0.65)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 54, 20, 44),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Image.asset(
                                  imageAssetFor(c.id),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Text(c.imageEmoji, style: const TextStyle(fontSize: 84)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: EdgeInsets.all(wide ? 28 : 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _InfoPill(icon: Icons.public, label: c.origin, color: c.color),
                                _InfoPill(icon: Icons.history_edu, label: c.era, color: c.color),
                                _InfoPill(icon: Icons.category, label: c.category, color: c.color),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton.tonalIcon(
                                  key: const Key('detailFavButton'),
                                  onPressed: () => _app.toggleFavorite(c.id),
                                  icon: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 18, color: fav ? Colors.red : null),
                                  label: Text(fav ? 'Favourited' : 'Add Favourite'),
                                ),
                                OutlinedButton.icon(
                                  key: const Key('detailCharBookmarkButton'),
                                  onPressed: () => _app.toggleBookmarkCharacter(c.id),
                                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, size: 18),
                                  label: Text(saved ? 'Bookmarked' : 'Bookmark Character'),
                                ),
                                OutlinedButton.icon(
                                  key: const Key('detailStoryBookmarkButton'),
                                  onPressed: () => _app.toggleBookmarkStory(c.id),
                                  icon: Icon(storySaved ? Icons.menu_book : Icons.bookmark_add_outlined, size: 18),
                                  label: Text(storySaved ? 'Story Saved' : 'Save Story'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            const _ProfileHeading(title: 'Illustrations'),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: AspectRatio(
                                aspectRatio: 16 / 11,
                                child: _IllustrationVariant(index: _selectedIllustration, character: c),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: List.generate(3, (i) {
                                final labels = ['Classic Portrait', 'Temple Mural', 'Parchment Scroll'];
                                final sel = _selectedIllustration == i;
                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                                    child: InkWell(
                                      onTap: () => setState(() => _selectedIllustration = i),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                        decoration: BoxDecoration(
                                          color: sel ? c.color : Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: c.color.withValues(alpha: 0.35)),
                                        ),
                                        child: Text(labels[i], textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: sel ? Colors.white : c.color)),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: lore.symbols.map((s) => Chip(
                                avatar: Icon(Icons.auto_awesome, size: 14, color: c.color),
                                label: Text(s, style: const TextStyle(fontSize: 12)),
                                backgroundColor: Colors.white,
                                side: BorderSide(color: c.color.withValues(alpha: 0.2)),
                              )).toList(),
                            ),
                            const SizedBox(height: 24),
                            const _ProfileHeading(title: 'Description'),
                            const SizedBox(height: 8),
                            Text(c.description, style: const TextStyle(fontSize: 15.5, height: 1.6, color: Colors.black87)),
                            const SizedBox(height: 22),
                            const _ProfileHeading(title: 'Background'),
                            const SizedBox(height: 8),
                            Text(_background, style: const TextStyle(fontSize: 15, height: 1.7, color: Colors.black87)),
                            const SizedBox(height: 22),
                            const _ProfileHeading(title: 'Cultural Significance'),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: c.color.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(16),
                                border: Border(left: BorderSide(color: c.color, width: 4)),
                              ),
                              child: Text(lore.culturalSignificance, style: const TextStyle(fontSize: 15, height: 1.65, color: Color(0xFF2D201B))),
                            ),
                            const SizedBox(height: 22),
                            const _ProfileHeading(title: 'Interesting Facts'),
                            const SizedBox(height: 10),
                            ...List.generate(lore.interestingFacts.length, (i) {
                              return Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFEFE3D8)),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 13,
                                      backgroundColor: c.color.withValues(alpha: 0.15),
                                      child: Text('${i + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.color)),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(lore.interestingFacts[i], style: const TextStyle(fontSize: 14, height: 1.5))),
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 14),
                            const _ProfileHeading(title: 'Character Traits'),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: c.traits
                                  .split(RegExp(r'[•,]'))
                                  .map((t) => t.trim())
                                  .where((t) => t.isNotEmpty)
                                  .map((t) => ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 260),
                                        child: Chip(
                                          avatar: CircleAvatar(backgroundColor: c.color.withValues(alpha: 0.2), radius: 4),
                                          label: Text(t, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                                          backgroundColor: c.color.withValues(alpha: 0.1),
                                          side: BorderSide(color: c.color.withValues(alpha: 0.25)),
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                            _StoryCard(
                              color: c.color,
                              story: c.story,
                              fontSize: _storyFontSize,
                              moral: lore.moral,
                              onDecrease: _storyFontSize > 13 ? () => setState(() => _storyFontSize -= 1) : null,
                              onIncrease: _storyFontSize < 22 ? () => setState(() => _storyFontSize += 1) : null,
                            ),
                            const SizedBox(height: 26),
                            const _ProfileHeading(title: 'Related Characters'),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 148,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: related.length,
                                separatorBuilder: (_, _) => const SizedBox(width: 10),
                                itemBuilder: (_, i) {
                                  final r = related[i];
                                  return InkWell(
                                    onTap: () => _openRelated(r),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 112,
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFEFE3D8)),
                                      ),
                                      child: Column(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Image.asset(imageAssetFor(r.id), width: 66, height: 66, fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Text(r.imageEmoji, style: const TextStyle(fontSize: 36))),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(r.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.2)),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
      },
    );
  }
}

class _IllustrationVariant extends StatelessWidget {
  final int index;
  final StoryCharacter character;
  const _IllustrationVariant({required this.index, required this.character});

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      imageAssetFor(character.id),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => Container(
        color: character.color.withValues(alpha: 0.2),
        alignment: Alignment.center,
        child: Text(character.imageEmoji, style: const TextStyle(fontSize: 90)),
      ),
    );
    Widget framed;
    switch (index) {
      case 1:
        framed = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.9, 0.2, 0.1, 0, 30,
            0.1, 0.6, 0.1, 0, 10,
            0.0, 0.0, 0.4, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: Container(color: character.color.withValues(alpha: 0.4), child: img),
        );
        break;
      case 2:
        framed = ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.35, 0.35, 0.2, 0, 35,
            0.3, 0.32, 0.2, 0, 25,
            0.2, 0.25, 0.15, 0, 15,
            0, 0, 0, 1, 0,
          ]),
          child: img,
        );
        break;
      default:
        framed = img;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        framed,
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
            child: Text(character.name, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoPill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeading extends StatelessWidget {
  final String title;
  const _ProfileHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A)));
  }
}

class _StoryCard extends StatelessWidget {
  final Color color;
  final String story;
  final double fontSize;
  final String moral;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  const _StoryCard({
    required this.color,
    required this.story,
    required this.fontSize,
    required this.moral,
    this.onDecrease,
    this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = (story.split(' ').length / 180).ceil().clamp(1, 30);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6C98B), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_stories, color: color, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Traditional Story', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A))),
              ),
              IconButton(
                tooltip: 'Decrease font size',
                icon: const Icon(Icons.text_decrease, size: 20),
                onPressed: onDecrease,
              ),
              IconButton(
                tooltip: 'Increase font size',
                icon: const Icon(Icons.text_increase, size: 20),
                onPressed: onIncrease,
              ),
            ],
          ),
          Text('$minutes min read • Oral tradition', style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
          const Divider(height: 22),
          Text(story, style: TextStyle(fontSize: fontSize, height: 1.8, color: const Color(0xFF2D201B))),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text('Moral: $moral', style: TextStyle(fontSize: 13, height: 1.45, fontWeight: FontWeight.w600, color: color))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
