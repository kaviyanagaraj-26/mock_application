class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String category;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.category,
  });
}

const List<QuizQuestion> quizQuestions = <QuizQuestion>[
  QuizQuestion(
    id: 'q1',
    question: 'Which sweet is Lord Ganesha traditionally associated with?',
    options: ['Jalebi', 'Modak', 'Rasgulla', 'Ladoo only'],
    correctIndex: 1,
    explanation: 'Modak (sweet dumpling) is Ganesha\'s favourite offering and symbolises the sweetness of spiritual wisdom.',
    category: 'Mythology',
  ),
  QuizQuestion(
    id: 'q2',
    question: 'Who flew across the ocean to Lanka to find Sita in the Ramayana?',
    options: ['Sugriva', 'Vibhishana', 'Hanuman', 'Jambavan'],
    correctIndex: 2,
    explanation: 'Hanuman made the mighty leap across the sea to reach Lanka and locate Sita.',
    category: 'Mythology',
  ),
  QuizQuestion(
    id: 'q3',
    question: 'Which instrument does Lord Krishna carry in his hands in most depictions?',
    options: ['Veena', 'Flute (Bansuri)', 'Damaru', 'Conch'],
    correctIndex: 1,
    explanation: 'Krishna is famously depicted playing the Bansuri (bamboo flute), enchanting the people of Vrindavan.',
    category: 'Mythology',
  ),
  QuizQuestion(
    id: 'q4',
    question: 'Goddess Durga is most famously associated with riding which animal?',
    options: ['Lion', 'Peacock', 'Mouse', 'Swan'],
    correctIndex: 0,
    explanation: 'Durga rides a lion (or tiger), symbolising power, courage and mastery over fear.',
    category: 'Mythology',
  ),
  QuizQuestion(
    id: 'q5',
    question: 'Which goddess presides over learning, music and eloquence?',
    options: ['Lakshmi', 'Parvati', 'Saraswati', 'Durga'],
    correctIndex: 2,
    explanation: 'Goddess Saraswati is worshipped as the goddess of knowledge, music, arts and speech.',
    category: 'Mythology',
  ),
  QuizQuestion(
    id: 'q6',
    question: 'In the Mahabharata, to whom did Krishna deliver the Bhagavad Gita?',
    options: ['Bhishma', 'Karna', 'Arjuna', 'Yudhishthira'],
    correctIndex: 2,
    explanation: 'Krishna spoke the Bhagavad Gita to Arjuna on the battlefield of Kurukshetra.',
    category: 'Epics',
  ),
  QuizQuestion(
    id: 'q7',
    question: 'Whose oath of lifelong celibacy and service earned him the name Bhishma?',
    options: ['Pandu', 'Shantanu\'s son Devavrata', 'Drona', 'Dhritarashtra'],
    correctIndex: 1,
    explanation: 'Devavrata took the fierce vow (Bhishma Pratigya) to let his father Shantanu marry Satyavati.',
    category: 'Epics',
  ),
  QuizQuestion(
    id: 'q8',
    question: 'Karna is celebrated in folklore and the Mahabharata especially for which quality?',
    options: ['Generosity (Dana)', 'Singing', 'Gardening', 'Astrology'],
    correctIndex: 0,
    explanation: 'Karna is known as Daana Karna — the peerless giver who never refused a request for charity.',
    category: 'Epics',
  ),
  QuizQuestion(
    id: 'q9',
    question: 'Ekalavya proved his devotion to Dronacharya by offering what?',
    options: ['His bow', 'His kingdom', 'His right thumb', 'His chariot'],
    correctIndex: 2,
    explanation: 'Ekalavya cut off his right thumb as guru dakshina, showing extraordinary dedication.',
    category: 'Epics',
  ),
  QuizQuestion(
    id: 'q10',
    question: 'Tenali Rama served as a witty poet in the court of which famous king?',
    options: ['Emperor Ashoka', 'Krishnadevaraya', 'Chandragupta Maurya', 'Rajaraja Chola'],
    correctIndex: 1,
    explanation: 'Tenali Rama was one of the Ashtadiggajas in the Vijayanagara court of Krishnadevaraya.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q11',
    question: 'Birbal was one of the nine jewels (Navratnas) in whose court?',
    options: ['Emperor Akbar', 'Sher Shah Suri', 'Babur', 'Shah Jahan'],
    correctIndex: 0,
    explanation: 'Birbal (Mahesh Das) was a trusted advisor and wit in Mughal Emperor Akbar\'s court.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q12',
    question: 'Which clever spider trickster brought stories to the world in West African folklore?',
    options: ['Anansi', 'Panchatantra', 'Mungo', 'Sankofa'],
    correctIndex: 0,
    explanation: 'Anansi the Spider of Akan folklore won the world\'s stories from the sky god Nyame.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q13',
    question: 'Momotaro, the Japanese Peach Boy, travelled with which three animal companions?',
    options: ['Cat, Crow, Cow', 'Dog, Monkey, Pheasant', 'Horse, Tiger, Crane', 'Rabbit, Fox, Bear'],
    correctIndex: 1,
    explanation: 'Momotaro journeyed to Demon Island with a dog, a monkey and a pheasant.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q14',
    question: 'Which legendary Chinese heroine disguised herself as a man to take her father\'s place in the army?',
    options: ['Mulan', 'Sita', 'Scheherazade', 'Damayanti'],
    correctIndex: 0,
    explanation: 'Hua Mulan disguised herself as a soldier out of filial devotion to her aged father.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q15',
    question: 'Who narrated tales for 1,001 nights to transform Sultan Shahryar\'s heart?',
    options: ['Kaikeyi', 'Scheherazade', 'Kunti', 'Savitri'],
    correctIndex: 1,
    explanation: 'Scheherazade told cliff-hanging stories night after night in One Thousand and One Nights.',
    category: 'Folklore',
  ),
  QuizQuestion(
    id: 'q16',
    question: 'Thiruvalluvar is traditionally honoured for composing which classic Tamil text?',
    options: ['Silappatikaram', 'Thirukkural', 'Manimekalai', 'Kamba Ramayanam'],
    correctIndex: 1,
    explanation: 'Thiruvalluvar composed the Thirukkural, 1,330 couplets on virtue, wealth and love.',
    category: 'Regional',
  ),
  QuizQuestion(
    id: 'q17',
    question: 'Sant Tukaram, composer of beloved Abhang poems, belonged to which devotional tradition?',
    options: ['Warkari (Maharashtra)', 'Sikh Gurmat', 'Sufi Punjab', 'Vachana (Karnataka)'],
    correctIndex: 0,
    explanation: 'Sant Tukaram was a 17th-century saint-poet of the Warkari tradition of Maharashtra.',
    category: 'Regional',
  ),
  QuizQuestion(
    id: 'q18',
    question: 'Pabuji Rathore, a folk deity-hero whose stories are sung with painted phad scrolls, belongs to which state?',
    options: ['Kerala', 'Rajasthan', 'Assam', 'Odisha'],
    correctIndex: 1,
    explanation: 'Pabuji is a legendary folk hero of Marwar, Rajasthan, celebrated through Phad paintings and Bhopos.',
    category: 'Regional',
  ),
];

List<QuizQuestion> quizForCategory(String category) {
  if (category == 'All') return List<QuizQuestion>.of(quizQuestions);
  return quizQuestions.where((q) => q.category == category).toList();
}
