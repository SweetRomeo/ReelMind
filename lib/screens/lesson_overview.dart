import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/learning_reel.dart';

String quizStatusLabel(AppLocalizations l10n, bool? result) => switch (result) {
  null => l10n.quizUnanswered,
  true => l10n.quizAnsweredCorrectly,
  false => l10n.quizAnsweredIncorrectly,
};

sealed class LessonOverviewChoice {
  const LessonOverviewChoice();
}

final class OpenLesson extends LessonOverviewChoice {
  const OpenLesson(this.index);
  final int index;
}

final class ReviewLessons extends LessonOverviewChoice {
  const ReviewLessons(this.lessons);
  final List<LessonId> lessons;
}

String lessonProgressLabel(
  AppLocalizations l10n,
  List<LearningReel> reels,
  Map<LessonId, bool> results,
) {
  final answers = reels.map((reel) => results[reel.id]).whereType<bool>();
  return l10n.progressSummary(
    answers.length,
    answers.where((correct) => correct).length,
    reels.length,
  );
}

List<LessonId> _missedLessons(
  List<LearningReel> reels,
  Map<LessonId, bool> results,
) => [
  for (final reel in reels)
    if (results[reel.id] == false) reel.id,
];

class LessonProgressSummary extends StatelessWidget {
  const LessonProgressSummary({
    super.key,
    required this.reels,
    required this.results,
  });

  final List<LearningReel> reels;
  final Map<LessonId, bool> results;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unanswered = reels.indexWhere(
      (reel) => !results.containsKey(reel.id),
    );
    final missed = _missedLessons(reels, results);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.lessonProgress,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            Text(lessonProgressLabel(l10n, reels, results)),
            const SizedBox(height: 20),
            if (unanswered >= 0)
              FilledButton.icon(
                onPressed: () => Navigator.pop(context, OpenLesson(unanswered)),
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.continueWithLesson(reels[unanswered].title)),
              ),
            if (missed.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, ReviewLessons(missed)),
                icon: const Icon(Icons.replay),
                label: Text(l10n.reviewMistakes(missed.length)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.backToFeed),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonOverview extends StatefulWidget {
  const LessonOverview({
    super.key,
    required this.reels,
    required this.results,
    required this.savedLessons,
    required this.activeIndex,
  });

  final List<LearningReel> reels;
  final Map<LessonId, bool> results;
  final Set<LessonId> savedLessons;
  final int activeIndex;

  @override
  State<LessonOverview> createState() => _LessonOverviewState();
}

class _LessonOverviewState extends State<LessonOverview> {
  bool _savedOnly = false;
  bool _unansweredOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visibleLessons = [
      for (final (index, reel) in widget.reels.indexed)
        if ((!_savedOnly || widget.savedLessons.contains(reel.id)) &&
            (!_unansweredOnly || !widget.results.containsKey(reel.id)))
          (index, reel),
    ];
    final missed = _missedLessons(widget.reels, widget.results);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.lessonOverview,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: Text(l10n.savedLessons),
                      selected: _savedOnly,
                      onSelected: (selected) =>
                          setState(() => _savedOnly = selected),
                    ),
                    FilterChip(
                      label: Text(l10n.unansweredLessons),
                      selected: _unansweredOnly,
                      onSelected: (selected) =>
                          setState(() => _unansweredOnly = selected),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_savedOnly && visibleLessons.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  ReviewLessons([
                    for (final (_, reel) in visibleLessons) reel.id,
                  ]),
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(l10n.startQuizRound(visibleLessons.length)),
              ),
            )
          else if (!_savedOnly && !_unansweredOnly && missed.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, ReviewLessons(missed)),
                icon: const Icon(Icons.replay),
                label: Text(l10n.reviewMistakes(missed.length)),
              ),
            ),
          if (visibleLessons.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Text(switch (_savedOnly) {
                true when widget.savedLessons.isEmpty => l10n.noSavedLessons,
                true => l10n.allSavedLessonsAnswered,
                false => l10n.allLessonsAnswered,
              }),
            ),
          for (final (index, reel) in visibleLessons)
            ListTile(
              leading: Icon(reel.icon),
              title: Text(reel.title),
              subtitle: Text(quizStatusLabel(l10n, widget.results[reel.id])),
              selected: index == widget.activeIndex,
              onTap: () => Navigator.pop(context, OpenLesson(index)),
            ),
        ],
      ),
    );
  }
}
