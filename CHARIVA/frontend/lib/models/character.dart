import 'package:flutter/material.dart';
import '../data/indian_characters.dart';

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
  final String category;
  final String background;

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
    this.category = 'World',
    this.background = '',
  });
}

const worldCharacters = <StoryCharacter>[
  StoryCharacter(
    id: '1',
    name: 'Anansi',
    origin: 'West African Folklore',
    era: 'Traditional',
    imageEmoji: '\u{1F577}\u{FE0F}',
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
    imageEmoji: '\u{2694}\u{FE0F}',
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
    imageEmoji: '\u{1F451}',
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
    imageEmoji: '\u{1F319}',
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
    imageEmoji: '\u{1F351}',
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
    imageEmoji: '\u{1FA94}',
    description: 'The witty poet and advisor known for his clever solutions.',
    traits: 'Witty • Wise • Humorous',
    story:
        'Tenali Ramakrishna was a poet and advisor in the court of King Krishnadevaraya. Famous for his quick wit and humorous tales, he solved problems with intelligence and compassion, making him a beloved figure in Indian folk tradition.',
    color: Color(0xFFEA580C),
  ),
];

String imageAssetFor(String id) => 'assets/images/char_$id.png';

final List<StoryCharacter> characters = <StoryCharacter>[
  ...worldCharacters.where((c) => c.name != 'Tenali Rama'),
  ...indianCharacters,
];

final List<StoryCharacter> allCharacters = characters;


