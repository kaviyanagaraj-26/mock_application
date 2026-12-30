import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';

typedef QuizCompletionCallback = void Function(String category, int score, int total);
typedef QuizDetailedCallback = void Function(String category, int score, int total, List<int> answers, List<QuizQuestion> asked);

class QuizPage extends StatefulWidget {
  final bool embedded;
  final QuizCompletionCallback? onQuizCompleted;
  final QuizDetailedCallback? onQuizDetailedResult;

  const QuizPage({super.key, this.embedded = false, this.onQuizCompleted, this.onQuizDetailedResult});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const categories = ['All', 'Mythology', 'Epics', 'Folklore', 'Regional'];
  static const maxQuestions = 10;

  int stage = 0; // 0 intro, 1 playing, 2 results
  String selectedCategory = 'All';
  List<QuizQuestion> questions = [];
  final List<int?> answers = [];
  int current = 0;
  int score = 0;
  int round = 0;

  int? get selectedAnswer => answers.isEmpty ? null : answers[current];
  QuizQuestion get currentQuestion => questions[current];

  void startQuiz() {
    final pool = quizForCategory(selectedCategory);
    final offset = round % pool.length;
    final rotated = <QuizQuestion>[...pool.skip(offset), ...pool.take(offset)];
    final chosen = rotated.take(maxQuestions).toList();
    setState(() {
      round++;
      questions = chosen;
      answers
        ..clear()
        ..addAll(List<int?>.filled(chosen.length, null));
      current = 0;
      score = 0;
      stage = 1;
    });
  }

  void submitAnswer(int optionIndex) {
    if (answers[current] != null) return; // lock once validated
    final correct = optionIndex == currentQuestion.correctIndex;
    setState(() {
      answers[current] = optionIndex;
      if (correct) score++;
    });
  }

  void nextQuestion() {
    if (selectedAnswer == null) return;
    if (current + 1 >= questions.length) {
      widget.onQuizCompleted?.call(selectedCategory, score, questions.length);
      widget.onQuizDetailedResult?.call(
        selectedCategory,
        score,
        questions.length,
        answers.map((e) => e ?? -1).toList(),
        List<QuizQuestion>.from(questions),
      );
      setState(() => stage = 2);
    } else {
      setState(() => current++);
    }
  }

  String get performanceFeedback {
    final pct = questions.isEmpty ? 0 : (score * 100 / questions.length).round();
    if (pct >= 80) return 'Outstanding! You have a wonderful grasp of traditional legends.';
    if (pct >= 50) return 'Well done! Explore a few more stories and you will reach mastery.';
    return 'Good effort! Read the character profiles and try the quiz again to improve.';
  }

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: switch (stage) {
            0 => _buildIntro(),
            1 => _buildQuestion(),
            _ => _buildResults(),
          },
        ),
      ),
    );

    if (widget.embedded) {
      return ColoredBox(color: const Color(0xFFFFF8F3), child: content);
    }
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A2E),
        foregroundColor: Colors.white,
        title: const Text('Culture & Legends Quiz', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: content,
    );
  }

  Widget _buildIntro() {
    final count = quizForCategory(selectedCategory).take(maxQuestions).length;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF8B3A2E), Color(0xFFD97706)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.psychology_alt, color: Colors.white, size: 40),
                SizedBox(height: 10),
                Text('Interactive Culture Quiz', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                SizedBox(height: 6),
                Text('Test your knowledge of characters, stories, origins and traditions.', style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Choose a category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((c) {
              final sel = c == selectedCategory;
              return ChoiceChip(
                label: Text(c),
                selected: sel,
                selectedColor: const Color(0xFF8B3A2E),
                labelStyle: TextStyle(color: sel ? Colors.white : const Color(0xFF3B1F1A), fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => selectedCategory = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Text('$count multiple-choice questions \u{2022} Instant feedback \u{2022} Full score summary', style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('quizStartButton'),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B3A2E), padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: startQuiz,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Quiz', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion() {
    final q = currentQuestion;
    final chosen = selectedAnswer;
    const labels = ['A', 'B', 'C', 'D'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Question ${current + 1} of ${questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF3B1F1A))),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF8B3A2E).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text('Score: $score', key: const Key('quizScoreBadge'), style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF8B3A2E), fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (current + (chosen != null ? 1 : 0)) / questions.length,
                backgroundColor: const Color(0xFFEADFD8),
                color: const Color(0xFF8B3A2E),
                minHeight: 6,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEFE3D8))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q.category.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF8B3A2E))),
                      const SizedBox(height: 6),
                      Text(q.question, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.4, color: Color(0xFF2D201B))),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(q.options.length, (i) {
                  Color border = const Color(0xFFE6D8CE);
                  Color bg = Colors.white;
                  Widget? trailing;
                  if (chosen != null) {
                    if (i == q.correctIndex) {
                      border = const Color(0xFF1B8A4B);
                      bg = const Color(0xFFE9F7EF);
                      trailing = const Icon(Icons.check_circle, color: Color(0xFF1B8A4B), size: 20);
                    } else if (i == chosen) {
                      border = const Color(0xFFC62828);
                      bg = const Color(0xFFFDECEA);
                      trailing = const Icon(Icons.cancel, color: Color(0xFFC62828), size: 20);
                    }
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      key: Key('quizOption_$i'),
                      onTap: chosen == null ? () => submitAnswer(i) : null,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: chosen != null && (i == q.correctIndex || i == chosen) ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: const Color(0xFF8B3A2E).withValues(alpha: 0.12),
                              child: Text(labels[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF8B3A2E))),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(q.options[i], style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600))),
                            if (trailing != null) trailing,
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (chosen != null) ...[
                  Container(
                    key: const Key('quizFeedback'),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: chosen == q.correctIndex ? const Color(0xFFE9F7EF) : const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: chosen == q.correctIndex ? const Color(0xFF1B8A4B) : const Color(0xFFD97706)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chosen == q.correctIndex ? 'Correct! Well done!' : 'Not quite! Correct answer: ${q.options[q.correctIndex]}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                            color: chosen == q.correctIndex ? const Color(0xFF1B8A4B) : const Color(0xFFB25B00),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(q.explanation, style: const TextStyle(fontSize: 13.5, height: 1.45, color: Colors.black87)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('quizNextButton'),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B3A2E), padding: const EdgeInsets.symmetric(vertical: 15)),
                    onPressed: nextQuestion,
                    child: Text(current + 1 >= questions.length ? 'See Results' : 'Next Question', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final total = questions.length;
    final pct = total == 0 ? 0 : (score * 100 / total).round();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF8B3A2E), Color(0xFFC96A2B)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('Quiz Results', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('$score / $total', key: const Key('quizFinalScore'), style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
                Text('$pct% \u{2022} $selectedCategory', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Text(performanceFeedback, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4)),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Answer Review & Feedback', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF3B1F1A))),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: total,
            itemBuilder: (_, i) {
              final q = questions[i];
              final a = answers[i];
              final ok = a == q.correctIndex;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? const Color(0xFF1B8A4B) : const Color(0xFFC62828), size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(q.question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Your answer: ${a != null ? q.options[a] : 'Not answered'}', style: TextStyle(fontSize: 13, color: ok ? const Color(0xFF1B8A4B) : const Color(0xFFC62828))),
                      if (!ok) Text('Correct answer: ${q.options[q.correctIndex]}', style: const TextStyle(fontSize: 13, color: Color(0xFF1B8A4B), fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(q.explanation, style: const TextStyle(fontSize: 12.5, color: Colors.black54, height: 1.4)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => stage = 0),
                  child: const Text('Change Category'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('quizPlayAgainButton'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B3A2E)),
                  onPressed: startQuiz,
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text('Play Again'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
