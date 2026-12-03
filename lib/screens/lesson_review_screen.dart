import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../l10n/app_localizations.dart';
import '../models/learning_reel.dart';
import '../models/quiz_question.dart';
import 'quiz_screen.dart';

class LessonReviewScreen extends StatefulWidget {
  const LessonReviewScreen({
    super.key,
    required this.lessons,
    required this.onAnswer,
  });

  final List<LessonId> lessons;
  final Future<void> Function(LessonId lesson, bool correct) onAnswer;

  @override
  State<LessonReviewScreen> createState() => _LessonReviewScreenState();
}

class _LessonReviewScreenState extends State<LessonReviewScreen> {
  late List<LessonId> _round = widget.lessons;
  final _selections = <int>[];
  int _index = 0;

  void _retryMissed(List<LessonId> missed) {
    setState(() {
      _round = missed;
      _selections.clear();
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = _round.length;
    if (_index < total) {
      final lesson = _round[_index];
      final question = quizForReel(lesson, l10n);
      final nextIndex = _index + 1;
      return QuizScreen(
        key: ValueKey(lesson),
        question: question,
        title: l10n.reviewQuestion(nextIndex, total),
        hasVideo: false,
        nextLabel: nextIndex == total ? l10n.seeResults : l10n.nextQuestion,
        onAnswer: (selected) async {
          await widget.onAnswer(lesson, question.isCorrect(selected));
          if (mounted) _selections.add(selected);
        },
        onNext: () => setState(() => _index = nextIndex),
      );
    }

    final answers = [
      for (final (index, lesson) in _round.indexed)
        (
          lesson: lesson,
          question: quizForReel(lesson, l10n),
          selected: _selections[index],
        ),
    ];
    final missed = [
      for (final answer in answers)
        if (!answer.question.isCorrect(answer.selected)) answer.lesson,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reviewComplete)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.reviewScore(total - missed.length, total),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  if (missed.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _retryMissed(missed),
                      icon: const Icon(Icons.replay),
                      label: Text(l10n.reviewMistakes(missed.length)),
                    ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.backToFeed),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.roundAnswers,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  for (final answer in answers)
                    _AnswerTile(
                      question: answer.question,
                      selected: answer.selected,
                      onOpenLesson: () => Navigator.pop(context, answer.lesson),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.question,
    required this.selected,
    required this.onOpenLesson,
  });

  final QuizQuestion question;
  final int selected;
  final VoidCallback onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final correct = question.isCorrect(selected);
    return ExpansionTile(
      title: Text(question.question),
      subtitle: Text(
        correct ? l10n.quizAnsweredCorrectly : l10n.quizAnsweredIncorrectly,
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(l10n.yourAnswer(question.options[selected])),
        if (!correct)
          Text(l10n.correctAnswer(question.options[question.correctIndex])),
        const SizedBox(height: 8),
        Text(question.explanation),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onOpenLesson,
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(l10n.openLessonInFeed),
        ),
      ],
    );
  }
}
