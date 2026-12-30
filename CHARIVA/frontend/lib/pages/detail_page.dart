import 'package:flutter/material.dart';
import '../models/character.dart';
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
  late bool fav;
  final Set<String> bookmarked = {};
  static final Set<String> _bookmarks = {};

  @override
  void initState() {
    super.initState();
    fav = widget.isFavorite;
    AppState.instance.markViewed(widget.character.id);
  }

  String get _background {
    final b = widget.character.background;
    if (b.isNotEmpty) return b;
    final c = widget.character;
    return '${c.name} belongs to ${c.origin} (${c.era}). Passed down through oral storytelling, songs and classical literature, this ${c.category.toLowerCase()} tradition preserves moral values, cultural memory and artistic expression across generations.';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    final isSaved = _bookmarks.contains(c.id);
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
                      tooltip: 'Bookmark story',
                      icon: Icon(_bookmarks.contains(c.id) || bookmarked.contains(c.id) || isSaved
                          ? Icons.bookmark
                          : Icons.bookmark_border),
                      onPressed: () {
                        setState(() {
                          if (_bookmarks.contains(c.id)) {
                            _bookmarks.remove(c.id);
                          } else {
                            _bookmarks.add(c.id);
                          }
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(_bookmarks.contains(c.id) ? 'Bookmarked ${c.name}' : 'Bookmark removed')),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: fav ? 'Remove favourite' : 'Add favourite',
                      icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                      onPressed: () {
                        widget.onToggleFavorite();
                        setState(() => fav = !fav);
                      },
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
                                  errorBuilder: (_, __, ___) => Center(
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
                            const SizedBox(height: 22),
                            const _ProfileHeading(title: 'Description'),
                            const SizedBox(height: 8),
                            Text(c.description, style: const TextStyle(fontSize: 15.5, height: 1.6, color: Colors.black87)),
                            const SizedBox(height: 22),
                            const _ProfileHeading(title: 'Background'),
                            const SizedBox(height: 8),
                            Text(_background, style: const TextStyle(fontSize: 15, height: 1.7, color: Colors.black87)),
                            const SizedBox(height: 22),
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
                            _StoryCard(color: c.color, story: c.story),
                            const SizedBox(height: 24),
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
  const _StoryCard({required this.color, required this.story});

  @override
  Widget build(BuildContext context) {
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
            ],
          ),
          const Divider(height: 22),
          Text(story, style: const TextStyle(fontSize: 15.5, height: 1.8, color: Color(0xFF2D201B))),
          const SizedBox(height: 14),
          Text('— As retold in ${'the oral tradition'}', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: color)),
        ],
      ),
    );
  }
}
