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

  @override
  void initState() {
    super.initState();
    fav = widget.isFavorite;
    AppState.instance.markViewed(widget.character.id);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 700;
            final hero = _HeroBanner(
              color: c.color,
              emoji: c.imageEmoji,
              height: wide ? 380 : 220,
            );
            final info = _InfoContent(character: c);
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: wide ? 320 : 210,
                  pinned: true,
                  backgroundColor: c.color,
                  foregroundColor: Colors.white,
                  actions: [
                    IconButton(
                      tooltip: fav ? 'Remove favorite' : 'Add favorite',
                      icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                      onPressed: () {
                        widget.onToggleFavorite();
                        setState(() => fav = !fav);
                      },
                    )
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      c.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    background: hero,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: EdgeInsets.all(wide ? 28 : 18),
                        child: wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: info),
                                  const SizedBox(width: 24),
                                  Expanded(child: _QuoteCard(color: c.color)),
                                ],
                              )
                            : info,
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

class _HeroBanner extends StatelessWidget {
  final Color color;
  final String emoji;
  final double height;
  const _HeroBanner({required this.color, required this.emoji, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 88)),
      ),
    );
  }
}

class _InfoContent extends StatelessWidget {
  final StoryCharacter character;
  const _InfoContent({required this.character});

  @override
  Widget build(BuildContext context) {
    final c = character;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip(Icons.public, c.origin),
            _chip(Icons.history_edu, c.era),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Traits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          c.traits,
          style: TextStyle(fontSize: 15, color: c.color, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        const Text('The Story', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          c.story,
          style: const TextStyle(fontSize: 15, height: 1.7, color: Colors.black87),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: character.color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final Color color;
  const _QuoteCard({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: const Text(
        '"Every tradition carries a story, and every story carries a soul."',
        style: TextStyle(fontStyle: FontStyle.italic, fontSize: 14, height: 1.5),
        textAlign: TextAlign.center,
      ),
    );
  }
}

