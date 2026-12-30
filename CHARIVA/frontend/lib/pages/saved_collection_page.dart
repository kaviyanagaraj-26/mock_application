import 'package:flutter/material.dart';
import '../models/character.dart';
import '../state/app_state.dart';
import '../state/offline_library.dart';
import '../services/connectivity_service.dart';
import 'detail_page.dart';

class SavedCollectionPage extends StatefulWidget {
  final bool embedded;
  final VoidCallback? onExplore;

  const SavedCollectionPage({super.key, this.embedded = false, this.onExplore});

  @override
  State<SavedCollectionPage> createState() => _SavedCollectionPageState();
}

class _SavedCollectionPageState extends State<SavedCollectionPage> {
  final _app = AppState.instance;
  String filter = 'All';

  List<StoryCharacter> _byIds(Iterable<String> ids) {
    final list = <StoryCharacter>[];
    for (final id in ids) {
      final c = OfflineLibrary.resolve(id);
      if (c != null) list.add(c);
    }
    return list;
  }

  void _openCharacter(BuildContext context, StoryCharacter c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          character: c,
          isFavorite: _app.isFavorite(c.id),
          onToggleFavorite: () => _app.toggleFavorite(c.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final favs = _byIds(_app.favorites.toList());
        final bkmChars = _byIds(_app.bookmarkedCharacters.toList());
        final bkmStories = _byIds(_app.bookmarkedStories.toList());
        final isEmptyAll = favs.isEmpty && bkmChars.isEmpty && bkmStories.isEmpty;

        final body = SafeArea(
          top: !widget.embedded,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: ListenableBuilder(
                  listenable: ConnectivityService.instance,
                  builder: (context, _) {
                    final online = ConnectivityService.instance.isOnline;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: online
                              ? const [Color(0xFF8B3A2E), Color(0xFFC96A2B)]
                              : const [Color(0xFF374151), Color(0xFF6B7280)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(online ? Icons.offline_bolt : Icons.cloud_off_outlined, color: Colors.white, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  online
                                      ? 'Saved offline on this device  •  ${favs.length} favourites · ${bkmChars.length} bookmarks · ${bkmStories.length} stories'
                                      : 'offline mode active — reading saved data  •  ${favs.length} favourites · ${bkmChars.length} bookmarks · ${bkmStories.length} stories',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cached on device: ${OfflineLibrary.cachedCount} items with full text and images',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: ['All', 'Favourites', 'Bookmarks', 'Stories'].map((f) {
                    final sel = filter == f;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          visualDensity: VisualDensity.compact,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                          label: Text(f, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: sel ? Colors.white : const Color(0xFF3B1F1A), fontWeight: FontWeight.w600, fontSize: 11.5)),
                          selected: sel,
                          selectedColor: const Color(0xFF8B3A2E),
                          onSelected: (_) => setState(() => filter = f),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (!isEmptyAll)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Clear saved collection?'),
                          content: const Text('This removes all saved favourites, bookmarks and stories from this device.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                            FilledButton(
                              onPressed: () {
                                _app.clearAllSaved();
                                Navigator.pop(ctx);
                              },
                              child: const Text('Clear All'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: const Text('Clear All', style: TextStyle(fontSize: 12)),
                  ),
                ),
              Expanded(
                child: _buildContent(context, favs, bkmChars, bkmStories),
              ),
            ],
          ),
        );

        if (widget.embedded) return body;
        return Scaffold(
          backgroundColor: const Color(0xFFFFF8F3),
          appBar: AppBar(
            backgroundColor: const Color(0xFF8B3A2E),
            foregroundColor: Colors.white,
            title: const Text('Saved Collection', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: body,
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, List<StoryCharacter> favs, List<StoryCharacter> bkmChars, List<StoryCharacter> bkmStories) {
    final showFav = filter == 'All' || filter == 'Favourites';
    final showBkm = filter == 'All' || filter == 'Bookmarks';
    final showStories = filter == 'All' || filter == 'Stories';
    final anyInFilter = (showFav && favs.isNotEmpty) || (showBkm && bkmChars.isNotEmpty) || (showStories && bkmStories.isNotEmpty);

    if (!anyInFilter) {
      final msg = filter == 'Favourites'
          ? 'No favourite characters saved yet.'
          : filter == 'Bookmarks'
              ? 'No bookmarked characters saved yet.'
              : filter == 'Stories'
                  ? 'No bookmarked stories saved yet.'
                  : 'Your saved collection is empty. Tap the heart or bookmark icon on any character to save it offline.';
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.collections_bookmark_outlined, size: 52, color: Color(0xFF8B3A2E)),
              const SizedBox(height: 12),
              Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, color: Colors.black87, height: 1.4)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  if (widget.onExplore != null) {
                    widget.onExplore!();
                  } else {
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: const Text('Explore Characters'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (showFav && favs.isNotEmpty) ...[
          _sectionHeader('Favourite Characters (${favs.length})', Icons.favorite),
          ...favs.map((c) => _savedTile(
            c,
            trailing: IconButton(
              tooltip: 'Remove favourite ${c.name}',
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => _app.removeFavorite(c.id),
            ),
            subtitleExtra: 'Favourite character',
          )),
          const SizedBox(height: 12),
        ],
        if (showBkm && bkmChars.isNotEmpty) ...[
          _sectionHeader('Bookmarked Characters (${bkmChars.length})', Icons.bookmark),
          ...bkmChars.map((c) => _savedTile(
            c,
            trailing: IconButton(
              tooltip: 'Remove bookmark ${c.name}',
              icon: const Icon(Icons.bookmark_remove, color: Color(0xFF8B3A2E)),
              onPressed: () => _app.removeBookmarkedCharacter(c.id),
            ),
            subtitleExtra: 'Bookmarked character',
          )),
          const SizedBox(height: 12),
        ],
        if (showStories && bkmStories.isNotEmpty) ...[
          _sectionHeader('Bookmarked Stories (${bkmStories.length})', Icons.auto_stories),
          ...bkmStories.map((c) => Card(
                key: Key('savedStory_${c.id}'),
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 1.5,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(imageAssetFor(c.id), width: 46, height: 46, fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Text(c.imageEmoji, style: const TextStyle(fontSize: 26))),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Story of ${c.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                Text(c.origin, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: c.color, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove story bookmark ${c.name}',
                            icon: const Icon(Icons.bookmark_remove, color: Color(0xFF8B3A2E)),
                            onPressed: () => _app.removeBookmarkedStory(c.id),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Text(c.story, style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF2D201B))),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _openCharacter(context, c),
                          child: const Text('Open Full Profile →', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF8B3A2E)),
          const SizedBox(width: 6),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A)))),
        ],
      ),
    );
  }

  Widget _savedTile(StoryCharacter c, {required Widget trailing, required String subtitleExtra}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: () => _openCharacter(context, c),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(imageAssetFor(c.id), width: 48, height: 48, fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Text(c.imageEmoji, style: const TextStyle(fontSize: 28))),
        ),
        title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
        subtitle: Text('${c.origin} • $subtitleExtra', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        trailing: trailing,
      ),
    );
  }
}
