import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../l10n/app_localizations.dart';
import '../models/learning_reel.dart';
import 'quiz_screen.dart';

class MistakeReviewScreen extends StatefulWidget {
  const MistakeReviewScreen({
    super.key,
    required this.lessons,
    required this.onAnswer,
  });

  final List<LessonId> lessons;
  final Future<void> Function(LessonId lesson, bool correct) onAnswer;

  @override
  State<MistakeReviewScreen> createState() => _MistakeReviewScreenState();
}

class _MistakeReviewScreenState extends State<MistakeReviewScreen> {
  late List<LessonId> _round = widget.lessons;
  final _missed = <LessonId>[];
  int _index = 0;

  void _retryMissed() {
    if (_missed.isEmpty) return;
    setState(() {
      _round = List.of(_missed);
      _missed.clear();
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = _round.length;
    if (_index < total) {
      final lesson = _round[_index];
      final nextIndex = _index + 1;
      return QuizScreen(
        key: ValueKey(lesson),
        question: quizForReel(lesson, l10n),
        title: l10n.reviewQuestion(nextIndex, total),
        hasVideo: false,
        nextLabel: nextIndex == total ? l10n.seeResults : l10n.nextQuestion,
        onAnswer: (correct) async {
          await widget.onAnswer(lesson, correct);
          if (mounted && !correct) _missed.add(lesson);
        },
        onNext: () => setState(() => _index = nextIndex),
      );
    }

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
                    l10n.reviewScore(total - _missed.length, total),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 24),
                  if (_missed.isNotEmpty)
                    FilledButton.icon(
                      onPressed: _retryMissed,
                      icon: const Icon(Icons.replay),
                      label: Text(l10n.reviewMistakes(_missed.length)),
                    ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.backToFeed),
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
