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

final class ReviewMistakes extends LessonOverviewChoice {
  const ReviewMistakes(this.lessons);
  final List<LessonId> lessons;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final missed = [
      for (final reel in widget.reels)
        if (widget.results[reel.id] == false) reel.id,
    ];
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.lessonOverview,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilterChip(
                  label: Text(l10n.savedLessons),
                  selected: _savedOnly,
                  onSelected: (selected) =>
                      setState(() => _savedOnly = selected),
                ),
              ],
            ),
          ),
          if (!_savedOnly && missed.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, ReviewMistakes(missed)),
                icon: const Icon(Icons.replay),
                label: Text(l10n.reviewMistakes(missed.length)),
              ),
            ),
          if (_savedOnly && widget.savedLessons.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Text(l10n.noSavedLessons),
            ),
          for (final (index, reel) in widget.reels.indexed)
            if (!_savedOnly || widget.savedLessons.contains(reel.id))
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
