import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chariva/data/quiz_questions.dart';
import 'package:chariva/pages/quiz_page.dart';

void main() {
  test('quiz bank has valid multiple-choice questions for all categories', () {
    expect(quizQuestions.length, greaterThanOrEqualTo(15));
    for (final q in quizQuestions) {
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4, reason: 'duplicate options in ${q.id}');
      expect(q.correctIndex, inInclusiveRange(0, 3));
      expect(q.explanation.isNotEmpty, isTrue);
    }
    for (final c in ['Mythology', 'Epics', 'Folklore', 'Regional']) {
      expect(quizForCategory(c).isNotEmpty, isTrue, reason: 'no quiz questions for $c');
    }
  });

  testWidgets('quiz validates answers, locks options, tracks score, and shows results and replay', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var reportedScore = -1;
    var reportedTotal = -1;
    await tester.pumpWidget(MaterialApp(
      home: QuizPage(
        onQuizCompleted: (cat, s, t) {
          reportedScore = s;
          reportedTotal = t;
        },
      ),
    ));

    await tester.tap(find.byKey(const Key('quizStartButton')));
    await tester.pump();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.byKey(const Key('quizNextButton')), findsNothing);

    final qs = quizForCategory('All').take(10).toList();
    final q1 = qs.first;
    final wrongIdx = q1.correctIndex == 0 ? 1 : 0;

    // First answer wrong to test incorrect feedback and no score increment.
    await tester.tap(find.byKey(Key('quizOption_$wrongIdx')));
    await tester.pump();
    expect(find.byKey(const Key('quizFeedback')), findsOneWidget);
    expect(find.textContaining('Not quite!'), findsOneWidget);
    expect((tester.widget(find.byKey(const Key('quizScoreBadge'))) as Text).data, 'Score: 0');

    // Tapping another option after answering must not change score or selection.
    await tester.tap(find.byKey(Key('quizOption_${q1.correctIndex}')), warnIfMissed: false);
    await tester.pump();
    expect(find.textContaining('Not quite!'), findsOneWidget);

    for (var i = 1; i < qs.length; i++) {
      final nextBtn = find.byKey(const Key('quizNextButton'));
      await tester.ensureVisible(nextBtn);
      await tester.pump();
      await tester.tap(nextBtn);
      await tester.pump();

      expect(find.text('Question ${i + 1} of ${qs.length}'), findsOneWidget);
      final q = qs[i];
      await tester.tap(find.byKey(Key('quizOption_${q.correctIndex}')));
      await tester.pump();
      expect(find.textContaining('Correct!'), findsWidgets);
    }

    final lastNext = find.byKey(const Key('quizNextButton'));
    await tester.ensureVisible(lastNext);
    await tester.pump();
    await tester.tap(lastNext);
    await tester.pump();

    expect(find.text('Quiz Results'), findsOneWidget);
    expect(find.text('9 / 10'), findsOneWidget);
    expect(find.text('Answer Review & Feedback'), findsOneWidget);
    expect(reportedScore, 9);
    expect(reportedTotal, 10);

    await tester.tap(find.byKey(const Key('quizPlayAgainButton')));
    await tester.pump();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect((tester.widget(find.byKey(const Key('quizScoreBadge'))) as Text).data, 'Score: 0');
    expect(tester.takeException(), isNull);
  });
}
