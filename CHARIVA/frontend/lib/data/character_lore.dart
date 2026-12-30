import '../models/character.dart';

class CharacterLore {
  final String culturalSignificance;
  final List<String> interestingFacts;
  final List<String> symbols;
  final String moral;
  final List<String> keywords;

  const CharacterLore({
    required this.culturalSignificance,
    required this.interestingFacts,
    required this.symbols,
    required this.moral,
    required this.keywords,
  });
}

const _specific = <String, CharacterLore>{
  '1': CharacterLore(
    culturalSignificance: 'Anansi is the heart of Akan and West African storytelling. His tales travelled with enslaved Africans to the Caribbean and Americas, becoming symbols of resilience and survival through wit.',
    interestingFacts: [
      'Anansi won all the world\'s stories from the sky god Nyame by capturing four impossible creatures.',
      'In Caribbean folklore, tales of Anansi are traditionally called "Anansi stories" and told with call-and-response songs.',
      'His spider body represents creativity — just as a spider weaves a web, Anansi weaves stories.',
    ],
    symbols: ['Spider Web', 'Calabash of Stories', 'Sky God Nyame'],
    moral: 'Cleverness and creativity can achieve what brute strength cannot.',
    keywords: ['spider', 'trickster', 'west africa', 'ghana', 'caribbean', 'akan', 'nyame', 'web', 'stories'],
  ),
  '2': CharacterLore(
    culturalSignificance: 'Mulan embodies filial piety (xiao) and courage in Chinese culture. Her legend has inspired poetry, opera, films and discussions of women\'s strength across East Asia.',
    interestingFacts: [
      'The earliest known source is the Northern Wei era poem "The Ballad of Mulan".',
      'Mulan served in the army for twelve years without her identity being discovered, according to the ballad.',
      'When offered rewards by the emperor, she asked only for a camel to take her home to her family.',
    ],
    symbols: ['Sword', 'Magnolia Blossom', 'Armour'],
    moral: 'True honour lies in devotion to family and courage to do what is right.',
    keywords: ['china', 'chinese', 'warrior', 'woman', 'female', 'soldier', 'army', 'ballad', 'hua mulan', 'sword'],
  ),
  '3': CharacterLore(
    culturalSignificance: 'King Arthur and Camelot became the defining legend of chivalry in Britain and medieval Europe, shaping literature from Malory\'s Le Morte d\'Arthur to modern fantasy.',
    interestingFacts: [
      'Arthur may have been inspired by a 5th or 6th-century Romano-British war leader after the Roman withdrawal.',
      'Geoffrey of Monmouth popularised Arthur\'s story in "Historia Regum Britanniae" (c. 1136).',
      'The Round Table symbolised equality, as no knight sat higher than another.',
    ],
    symbols: ['Excalibur', 'Round Table', 'Camelot'],
    moral: 'Just leadership is grounded in honour, humility and service to others.',
    keywords: ['britain', 'english', 'king', 'camelot', 'excalibur', 'merlin', 'round table', 'knight', 'sword'],
  ),
  '4': CharacterLore(
    culturalSignificance: 'Scheherazade is an icon of storytelling itself, showing how narrative, wit and empathy can transform even a cruel heart. Her tales shaped world literature and music.',
    interestingFacts: [
      'She narrates stories across 1,001 nights to postpone her execution by Sultan Shahryar.',
      'Her frame story contains famous tales like Aladdin and Ali Baba, which were added in later Arabic versions.',
      'Rimsky-Korsakov\'s famous orchestral suite "Scheherazade" was inspired by her tales.',
    ],
    symbols: ['Book of Nights', 'Crescent Moon', 'Lantern'],
    moral: 'Stories have the power to heal, reform and save lives.',
    keywords: ['arabian', 'persian', '1001 nights', 'arabian nights', 'storyteller', 'sultan', 'middle east', 'islamic', 'narrator'],
  ),
  '5': CharacterLore(
    culturalSignificance: 'Momotaro is Japan\'s most beloved folk hero, celebrated for courage, filial gratitude and harmony between humans and animals. He remains a staple of children\'s picture books.',
    interestingFacts: [
      'His name combines "momo" (peach) and "taro" (eldest son).',
      'He travels to Onigashima (Demon Island) with a dog, a monkey and a pheasant, sharing kibi-dango millet dumplings.',
      'Modern scholars link the tale to traditions of sharing food and forming community bonds.',
    ],
    symbols: ['Giant Peach', 'Kibi-dango Dumpling', 'Banner'],
    moral: 'Kindness shared with companions becomes strength on any journey.',
    keywords: ['japan', 'japanese', 'peach', 'peach boy', 'ogre', 'oni', 'dumpling', 'monkey', 'dog', 'pheasant'],
  ),
  'i1': CharacterLore(
    culturalSignificance: 'Ganesha is the most widely worshipped deity across India and beyond, invoked at the start of journeys, weddings, exams, business ventures and artistic performances as the remover of obstacles.',
    interestingFacts: [
      'He is fond of modak (sweet dumplings), which symbolise the sweetness of spiritual reward.',
      'According to tradition, Ganesha wrote down the Mahabharata as sage Vyasa dictated it, breaking his own tusk to use as a stylus.',
      'His large ears remind devotees to listen more and speak less.',
      'His mouse companion, Mushika, symbolises desire and ego that wisdom must guide.',
    ],
    symbols: ['Modak Sweet', 'Broken Tusk', 'Mouse (Mushika)', 'Lotus'],
    moral: 'Wisdom, humility and perseverance remove every obstacle.',
    keywords: ['elephant', 'vinayaka', 'ganapati', 'modak', 'laddoo', 'tusk', 'mouse', 'obstacles', 'wisdom', 'maharashtra', 'ganesh'],
  ),
  'i2': CharacterLore(
    culturalSignificance: 'Hanuman is the supreme symbol of bhakti (selfless devotion) and strength in Hindu culture. Hanuman Chalisa is recited daily by millions for courage and protection.',
    interestingFacts: [
      'As a child he mistook the sun for a ripe fruit and leapt into the sky to swallow it.',
      'When asked what Rama meant to him, he tore open his chest to reveal Rama and Sita enshrined in his heart.',
      'His leap across the ocean to Lanka covered one hundred yojanas in a single bound.',
    ],
    symbols: ['Gada (Mace)', 'Saffron Tilak', 'Mountain of Herbs'],
    moral: 'True strength expresses itself through humility and selfless service.',
    keywords: ['monkey', 'vanara', 'bajrangbali', 'ramayana', 'lanka', 'sanjeevani', 'devotion', 'strength', 'sindoor', 'hanuman'],
  ),
  'i3': CharacterLore(
    culturalSignificance: 'Durga represents Shakti — divine feminine power that protects the universe from evil. Durga Puja in Bengal and Navaratri across India celebrate her victory over Mahishasura.',
    interestingFacts: [
      'Each of her ten arms holds a weapon gifted by a different god, uniting all divine powers in one form.',
      'Durga Puja in Kolkata is recognised by UNESCO as an Intangible Cultural Heritage of Humanity.',
      'She rides a lion or tiger, symbolising mastery over fear and animal instinct.',
    ],
    symbols: ['Trishul (Trident)', 'Lion', 'Red Hibiscus'],
    moral: 'Righteousness, courage and compassion always triumph over arrogance and evil.',
    keywords: ['durga puja', 'bengal', 'navaratri', 'mahishasura', 'shakti', 'lion', 'goddess', 'trident', 'warrior goddess'],
  ),
  'i4': CharacterLore(
    culturalSignificance: 'Krishna\'s life — from the cowherd child of Vrindavan to the charioteer of Kurukshetra and teacher of the Bhagavad Gita — shapes music, dance, painting and philosophy across South Asia.',
    interestingFacts: [
      'His divine play with the gopis is celebrated in the Raas Leela tradition of Manipur and Vrindavan.',
      'He delivered the Bhagavad Gita to Arjuna on the battlefield of Kurukshetra in eighteen chapters.',
      'His peacock feather symbolises beauty without vanity.',
    ],
    symbols: ['Bansuri Flute', 'Peacock Feather', 'Sudarshana Chakra'],
    moral: 'Perform your duty with love and without attachment to outcomes.',
    keywords: ['krishna', 'vrindavan', 'mathura', 'flute', 'peacock', 'gita', 'butter', 'govinda', 'janmashtami', 'cowherd'],
  ),
  'i5': CharacterLore(
    culturalSignificance: 'Saraswati presides over learning, music, speech and the arts. Students and musicians worship her during Vasant Panchami to seek clarity of mind and eloquence.',
    interestingFacts: [
      'She carries the veena, reminding us that true knowledge creates harmony.',
      'Her white sari and white swan represent purity of thought and discernment.',
      'She is also revered in Japanese Buddhism as Benzaiten.',
    ],
    symbols: ['Veena', 'White Swan', 'Sacred Books'],
    moral: 'Knowledge and humility together illuminate the world.',
    keywords: ['saraswati', 'education', 'learning', 'music', 'veena', 'swan', 'books', 'students', 'vasant panchami', 'knowledge'],
  ),
  'i7': CharacterLore(
    culturalSignificance: 'Rama is the ideal king, son and husband (Maryada Purushottam). The Ramayana\'s core values of dharma and truth have shaped law, theatre and temple art across South and Southeast Asia.',
    interestingFacts: [
      'Diwali is celebrated in Ayodhya to mark Rama\'s return home after fourteen years of exile.',
      'Versions of the Ramayana exist in Thai (Ramakien), Lao, Cambodian (Reamker) and Malay traditions.',
      'His bow, Kodanda, is the great bow of Shiva which only Sita\'s worthy suitor could lift.',
    ],
    symbols: ['Kodanda Bow', 'Quiver of Arrows', 'Crown'],
    moral: 'Keeping one\'s word and upholding dharma matters more than personal gain.',
    keywords: ['rama', 'ramayana', 'ayodhya', 'sita', 'sri ram', 'bow', 'arrow', 'dharma', 'diwali', 'ram'],
  ),
  'i8': CharacterLore(
    culturalSignificance: 'Sita is revered as an embodiment of purity, patience and inner strength. Her story inspires folk songs, classical dance and feminist reinterpretations across India and Southeast Asia.',
    interestingFacts: [
      'She was found as an infant in a furrow of the earth while her father King Janaka ploughed the field.',
      'She alone could lift Shiva\'s mighty bow to garland Rama.',
      'Sita is considered an avatar of Goddess Lakshmi.',
    ],
    symbols: ['Lotus Flower', 'Furrow of Earth', 'Sita-Kunda'],
    moral: 'Quiet dignity and steadfastness in truth are profound forms of courage.',
    keywords: ['sita', 'janaki', 'ayonija', 'earth', 'mythila', 'mithila', 'ramayana', 'lakshmi', 'patience'],
  ),
  'i9': CharacterLore(
    culturalSignificance: 'Arjuna\'s dialogue with Krishna forms the Bhagavad Gita, one of the world\'s most influential philosophical texts. He represents the disciplined warrior-scholar and devotion to duty.',
    interestingFacts: [
      'His bow Gandiva, gifted by Varuna, never lost a battle in his hands.',
      'As a boy he was so focused on archery that he shot the bird\'s eye target seeing only its eye.',
      'His other names include Partha, Kiriti and Savyasachin (ambidextrous archer).',
    ],
    symbols: ['Gandiva Bow', 'Conch (Devadatta)', 'Quiver'],
    moral: 'Focus, discipline and selfless duty overcome doubt and fear.',
    keywords: ['arjuna', 'archer', 'archery', 'gandiva', 'mahabharata', 'gita', 'kurukshetra', 'bow', 'pandava'],
  ),
  'i10': CharacterLore(
    culturalSignificance: 'Bhishma embodies the terrible weight of a vow and unshakeable loyalty to the throne of Hastinapura, a recurring theme in Indian ethics and debates about duty versus conscience.',
    interestingFacts: [
      'He earned the name Bhishma after taking the "Bhishma Pratigya" — an oath of celibacy and lifelong service to the throne.',
      'His father Shantanu granted him the boon of Ichcha Mrityu: choosing the moment of his own death.',
      'He fell on a bed of arrows and waited for Uttarayana to depart.',
    ],
    symbols: ['Bed of Arrows', 'White Flag', 'Oath'],
    moral: 'Pledges carry great responsibility and must be weighed against justice.',
    keywords: ['bhishma', 'pitamaha', 'gangaputra', 'vow', 'celibacy', 'mahabharata', 'hastinapura', 'loyalty'],
  ),
  'i11': CharacterLore(
    culturalSignificance: 'Karna is admired for generosity, loyalty and dignity amid tragedy. His life sparks enduring questions about merit, birth and social prejudice in Indian thought.',
    interestingFacts: [
      'Born with natural golden armour (Kavacha) and earrings (Kundala), he gave them away to Indra as charity.',
      'He was raised by a charioteer\'s family and knew discrimination throughout his life.',
      'He is honoured in Tamil folklore as the great philanthropist "Daana Karna".',
    ],
    symbols: ['Golden Armour', 'Sun Disc', 'Chariot Wheel'],
    moral: 'Generosity and friendship are noble even when life is unjust.',
    keywords: ['karna', 'radheya', 'suryaputra', 'danveer', 'charity', 'generosity', 'sun', 'mahabharata', 'champak'],
  ),
  'i12': CharacterLore(
    culturalSignificance: 'Draupadi\'s question in the Kuru sabha about dharma and justice remains one of Indian literature\'s most powerful moral challenges, inspiring modern feminist scholarship.',
    interestingFacts: [
      'She is believed to have been born from the sacrificial fire (Agni) in Drupada\'s yajna.',
      'Draupadi was also a skilled administrator who managed the vast revenues of Indraprastha.',
      'In Tamil tradition she is worshipped as a village goddess, Draupadi Amman.',
    ],
    symbols: ['Sacred Flame', 'Akshaya Patra', 'Blue Lotus'],
    moral: 'Stand firmly for dignity and never stay silent in the face of injustice.',
    keywords: ['draupadi', 'panchali', 'yajnaseni', 'fire', 'mahabharata', 'pandavas', 'dice', 'sabha', 'courage'],
  ),
  'i14': CharacterLore(
    culturalSignificance: 'Tenali Rama is celebrated across South India as the witty jester-poet of Krishnadevaraya\'s court, using humour to expose hypocrisy, pride and injustice.',
    interestingFacts: [
      'He is one of the Ashtadiggajas (eight great poets) in Krishnadevaraya\'s court at Vijayanagara.',
      'In one famous tale he pretends a dog is a divine ram to get mango pickles for his family.',
      'His humour often carried sharp social criticism disguised as comedy.',
    ],
    symbols: ['Lamp (Deepam)', 'Scroll of Poetry', 'Mango'],
    moral: 'Wit and common sense solve problems where arrogance fails.',
    keywords: ['tenali', 'tenali raman', 'tenali krishna', 'vijayanagara', 'krishnadevaraya', 'hampi', 'jester', 'humour', 'wit', 'andhra'],
  ),
  'i15': CharacterLore(
    culturalSignificance: 'Birbal\'s stories with Emperor Akbar are beloved classroom and bedtime tales across South Asia, teaching fairness, diplomacy and sharp thinking.',
    interestingFacts: [
      'Historically Mahesh Das, he was given the title "Raja Birbal" (the brave and noble one) by Akbar.',
      'He was one of the Navratnas (nine gems) of Akbar\'s court.',
      'In the classic story of the Khichdi, he proved that true dedication is like simmering near the pot, not far away.',
    ],
    symbols: ['Balance Scale', 'Royal Seal', 'Turban Feather'],
    moral: 'Justice tempered with wisdom and tact wins hearts.',
    keywords: ['birbal', 'akbar', 'mughal', 'delhi', 'navratna', 'minister', 'wit', 'justice', 'khichdi'],
  ),
};

const _fallbackByCategory = <String, CharacterLore>{
  'Epics': CharacterLore(
    culturalSignificance: 'Characters of the great Indian epics have shaped moral philosophy, classical dance, temple sculpture and regional theatre for over two millennia, retold in Sanskrit and dozens of regional languages.',
    interestingFacts: [
      'Regional retellings (Ramayanas and Mahabharatas in Hindi, Tamil, Telugu, Bengali and more) often add local characters and interpretations.',
      'Epic episodes are performed in classical art forms such as Kathakali, Kuchipudi, Yakshagana and Ramlila.',
      'Traditional oral reciters memorise thousands of verses across generations.',
    ],
    symbols: ['Conch Shell', 'Sacred Bow', 'Lotus'],
    moral: 'Dharma — righteous conduct — guides every great life through trials.',
    keywords: ['epic', 'mahabharata', 'ramayana', 'sanskrit', 'valmiki', 'vyasa', 'dharma', 'hero', 'warrior'],
  ),
  'Mythology': CharacterLore(
    culturalSignificance: 'Hindu mythological figures embody cosmic principles and natural forces, celebrated in temple festivals, Puranic recitation and daily worship across India and Southeast Asia.',
    interestingFacts: [
      'Puranas contain 18 major Mahapuranas and many Upapuranas preserving diverse myths.',
      'Iconography (mudras, vahanas and weapons) helps devotees recognise each deity\'s qualities.',
      'Temple processions (utsava murtis) bring these deities into vibrant community festivals.',
    ],
    symbols: ['Lotus', 'Conch & Discus', 'Lamp'],
    moral: 'Reverence, devotion and righteousness connect human life with the divine.',
    keywords: ['god', 'goddess', 'deity', 'purana', 'vedic', 'hindu', 'temple', 'worship', 'divine'],
  ),
  'Folklore': CharacterLore(
    culturalSignificance: 'Folktale heroes preserve practical wisdom, humour and social values through oral traditions told by grandparents, village storytellers and court poets across generations.',
    interestingFacts: [
      'Many famous tales have travelled along trade routes, appearing in Sanskrit, Persian and Arabic collections.',
      'Panchatantra fables were translated into over 200 languages worldwide.',
      'Oral performers often adapt endings to reflect local values and humour.',
    ],
    symbols: ['Story Scroll', 'Oil Lamp', 'Talking Bead'],
    moral: 'Wit, kindness and good judgement triumph over greed and folly.',
    keywords: ['folk', 'folktale', 'story', 'moral', 'fable', 'grandmother', 'village', 'legend', 'tale'],
  ),
  'Regional': CharacterLore(
    culturalSignificance: 'Regional saints, poets and folk heroes express the rich diversity of India\'s languages and bhakti, sufi and folk traditions, inspiring music, dance and community identity in their home states.',
    interestingFacts: [
      'Many regional saints composed in the language of common people rather than classical Sanskrit alone.',
      'Their compositions are still sung in kirtan, bhajan, baul, abhang and folk theatre traditions.',
      'Local festivals and phad or scroll paintings celebrate their lives and miracles.',
    ],
    symbols: ['Ektara', 'Prayer Beads', 'Scroll'],
    moral: 'Devotion, compassion and humility transcend barriers of caste and status.',
    keywords: ['bhakti', 'saint', 'singer', 'poet', 'music', 'song', 'folk', 'regional', 'tradition'],
  ),
  'World': CharacterLore(
    culturalSignificance: 'Legendary heroes and storytellers from world traditions carry universal themes of courage, wit and justice across cultures, retold in books, theatre and film.',
    interestingFacts: [
      'Oral storytellers preserved these legends long before they were written down.',
      'Artists and musicians around the world continue to reinterpret their adventures.',
      'Each retelling highlights values important to its own era and audience.',
    ],
    symbols: ['Ancient Tome', 'Compass', 'Star'],
    moral: 'Courage, wit and compassion make a hero timeless.',
    keywords: ['world', 'legend', 'myth', 'fable', 'hero', 'traditional'],
  ),
};

CharacterLore loreFor(StoryCharacter c) {
  final direct = _specific[c.id];
  if (direct != null) return direct;
  final base = _fallbackByCategory[c.category] ?? _fallbackByCategory['World']!;
  final extraFacts = <String>[
    '${c.name} comes from ${c.origin} (${c.era}) and is remembered for ${c.traits.replaceAll('•', ',')}.',
    ...base.interestingFacts,
  ];
  return CharacterLore(
    culturalSignificance: base.culturalSignificance,
    interestingFacts: extraFacts.take(3).toList(),
    symbols: base.symbols,
    moral: base.moral,
    keywords: <String>{...base.keywords, ...c.traits.toLowerCase().split('•').map((s) => s.trim()), c.category.toLowerCase()}.toList(),
  );
}
