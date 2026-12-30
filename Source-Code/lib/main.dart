import 'package:flutter/material.dart';

void main() {
  runApp(const CharivaApp());
}

class CharivaApp extends StatelessWidget {
  const CharivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CHARIVA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B3A2E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class StoryCharacter {
  final String id;
  final String name;
  final String origin;
  final String era;
  final String imageEmoji;
  final String description;
  final String traits;
  final String story;
  final Color color;

  const StoryCharacter({
    required this.id,
    required this.name,
    required this.origin,
    required this.era,
    required this.imageEmoji,
    required this.description,
    required this.traits,
    required this.story,
    required this.color,
  });
}

const characters = <StoryCharacter>[
  StoryCharacter(
    id: '1',
    name: 'Anansi',
    origin: 'West African Folklore',
    era: 'Traditional',
    imageEmoji: '🕷️',
    description: 'The clever spider trickster who brought stories to the world.',
    traits: 'Clever • Trickster • Storyteller',
    story:
        'Anansi the Spider is one of the most important characters of West African and Caribbean folklore. Known for his wit and cunning, Anansi often uses his intelligence to outsmart stronger opponents. In many tales, he is credited with bringing stories, wisdom, and knowledge to humanity.',
    color: Color(0xFFD97706),
  ),
  StoryCharacter(
    id: '2',
    name: 'Mulan',
    origin: 'Chinese Legend',
    era: 'Northern Wei Dynasty',
    imageEmoji: '⚔️',
    description: 'A brave warrior who disguised herself to protect her family.',
    traits: 'Brave • Loyal • Determined',
    story:
        'Hua Mulan is a legendary Chinese folk heroine who took her aged father\'s place in the army. Disguised as a man, she served with distinction for years. Her story celebrates courage, filial piety, and the strength to challenge expectations.',
    color: Color(0xFFDC2626),
  ),
  StoryCharacter(
    id: '3',
    name: 'King Arthur',
    origin: 'British Legend',
    era: 'Medieval',
    imageEmoji: '👑',
    description: 'The legendary king who united Britain and led the Knights of the Round Table.',
    traits: 'Noble • Just • Leader',
    story:
        'King Arthur is the central figure of Arthurian legend. Guided by Merlin and wielding Excalibur, he gathered the Knights of the Round Table in Camelot. His tales explore honor, loyalty, and the quest for a better world.',
    color: Color(0xFF2563EB),
  ),
  StoryCharacter(
    id: '4',
    name: 'Scheherazade',
    origin: 'Middle Eastern Folklore',
    era: 'One Thousand and One Nights',
    imageEmoji: '🌙',
    description: 'The master storyteller who saved her life with tales of wonder.',
    traits: 'Wise • Creative • Fearless',
    story:
        'Scheherazade is the legendary narrator of One Thousand and One Nights. Through her captivating stories told night after night, she transformed a king\'s heart and saved countless lives. She symbolizes the power of storytelling itself.',
    color: Color(0xFF7C3AED),
  ),
  StoryCharacter(
    id: '5',
    name: 'Momotaro',
    origin: 'Japanese Folklore',
    era: 'Edo Period Tales',
    imageEmoji: '🍑',
    description: 'The Peach Boy born to defeat ogres and bring peace.',
    traits: 'Heroic • Kind • Adventurous',
    story:
        'Momotaro, or Peach Boy, was found inside a giant peach by an elderly couple. When ogres threatened his land, he set out on a journey with loyal animal companions. His story teaches courage, teamwork, and kindness.',
    color: Color(0xFFEC4899),
  ),
  StoryCharacter(
    id: '6',
    name: 'Tenali Rama',
    origin: 'Indian Folklore',
    era: 'Vijayanagara Empire',
    imageEmoji: '🪔',
    description: 'The witty poet and advisor known for his clever solutions.',
    traits: 'Witty • Wise • Humorous',
    story:
        'Tenali Ramakrishna was a poet and advisor in the court of King Krishnadevaraya. Famous for his quick wit and humorous tales, he solved problems with intelligence and compassion, making him a beloved figure in Indian folk tradition.',
    color: Color(0xFFEA580C),
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String query = '';
  final Set<String> favorites = {};
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final filtered = characters.where((c) {
      final q = query.toLowerCase();
      final match = c.name.toLowerCase().contains(q) ||
          c.origin.toLowerCase().contains(q) ||
          c.traits.toLowerCase().contains(q);
      if (selectedIndex == 1) return match && favorites.contains(c.id);
      return match;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A2E),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CHARIVA',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            Text('Traditional Story Characters',
                style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'CHARIVA',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Discover traditional story characters from around the world.',
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF8B3A2E),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Search characters, origins...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  selectedIndex == 0 ? 'Explore Characters' : 'Your Favorites',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B1F1A),
                  ),
                ),
                const Spacer(),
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
                          selectedIndex == 1
                              ? 'No favorites yet'
                              : 'No characters found',
                          style: const TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final c = filtered[i];
                      final fav = favorites.contains(c.id);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(
                                  character: c,
                                  isFavorite: fav,
                                  onToggleFavorite: () => toggleFav(c.id),
                                ),
                              ),
                            );
                            setState(() {});
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: c.color.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(c.imageEmoji,
                                      style: const TextStyle(fontSize: 36)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(c.name,
                                                style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold)),
                                          ),
                                          IconButton(
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => toggleFav(c.id),
                                            icon: Icon(
                                              fav ? Icons.favorite : Icons.favorite_border,
                                              color: fav ? Colors.red : Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(c.origin,
                                          style: TextStyle(
                                              color: c.color,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(c.description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Colors.black87, height: 1.3)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => setState(() => selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.auto_stories_outlined), selectedIcon: Icon(Icons.auto_stories), label: 'Stories'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }

  void toggleFav(String id) {
    setState(() {
      if (favorites.contains(id)) {
        favorites.remove(id);
      } else {
        favorites.add(id);
      }
    });
  }
}

class DetailPage extends StatefulWidget {
  final StoryCharacter character;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  const DetailPage({super.key, required this.character, required this.isFavorite, required this.onToggleFavorite});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late bool fav;
  @override
  void initState() {
    super.initState();
    fav = widget.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.character;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: c.color,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
                onPressed: () {
                  widget.onToggleFavorite();
                  setState(() => fav = !fav);
                },
              )
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.color, c.color.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Text(c.imageEmoji, style: const TextStyle(fontSize: 96)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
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
                  Text(c.traits, style: TextStyle(fontSize: 15, color: c.color, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  const Text('The Story', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(c.story, style: const TextStyle(fontSize: 15, height: 1.7, color: Colors.black87)),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.color.withValues(alpha: 0.2)),
                    ),
                    child: const Text(
                      '"Every tradition carries a story, and every story carries a soul."',
                      style: TextStyle(fontStyle: FontStyle.italic, fontSize: 14, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: widget.character.color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}
