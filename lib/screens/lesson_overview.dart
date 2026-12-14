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
  Iterable<LearningReel> reels,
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
    final unanswered = [
      for (final (index, reel) in reels.indexed)
        if (!results.containsKey(reel.id)) index,
    ];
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
            if (unanswered.isNotEmpty) ...[
              FilledButton.icon(
                onPressed: () =>
                    Navigator.pop(context, OpenLesson(unanswered.first)),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  l10n.continueWithLesson(reels[unanswered.first].title),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  ReviewLessons([
                    for (final index in unanswered) reels[index].id,
                  ]),
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(l10n.practiceRemaining(unanswered.length)),
              ),
            ] else if (missed.length < reels.length)
              FilledButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  ReviewLessons([for (final reel in reels) reel.id]),
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(l10n.practiceAll(reels.length)),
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

enum _QuizFilter { all, unanswered, missed }

class _LessonOverviewState extends State<LessonOverview> {
  bool _savedOnly = false;
  _QuizFilter _quizFilter = _QuizFilter.all;
  final _search = TextEditingController();
  bool _searchOpen = false;

  bool _matchesQuiz(bool? result) => switch (_quizFilter) {
    _QuizFilter.all => true,
    _QuizFilter.unanswered => result == null,
    _QuizFilter.missed => result == false,
  };

  String _emptyMessage(AppLocalizations l10n, String query) {
    if (query.isNotEmpty) return l10n.noMatchingLessons;
    if (_savedOnly && widget.savedLessons.isEmpty) return l10n.noSavedLessons;
    if (_quizFilter == _QuizFilter.missed) {
      return _savedOnly ? l10n.noSavedMistakes : l10n.noMistakes;
    }
    return _savedOnly ? l10n.allSavedLessonsAnswered : l10n.allLessonsAnswered;
  }

  // Accept Turkish letters and their common unaccented keyboard equivalents.
  String _searchText(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll('ı', 'i')
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _searchText(_search.text).trim();
    final terms = query.split(RegExp(r'\s+'));
    final visibleLessons = [
      for (final (index, reel) in widget.reels.indexed)
        if ((!_savedOnly || widget.savedLessons.contains(reel.id)) &&
            _matchesQuiz(widget.results[reel.id]) &&
            (query.isEmpty ||
                terms.every(
                  _searchText('${reel.title} ${reel.category}').contains,
                )))
          (index, reel),
    ];
    final missed = _missedLessons(
      visibleLessons.map((item) => item.$2),
      widget.results,
    );
    final showRetry =
        missed.isNotEmpty && (!_savedOnly || _quizFilter == _QuizFilter.missed);
    // A single retry button is enough when it covers the entire selection.
    final showPractice =
        visibleLessons.isNotEmpty &&
        (_savedOnly ||
            _quizFilter == _QuizFilter.unanswered ||
            query.isNotEmpty) &&
        !(showRetry && missed.length == visibleLessons.length);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_searchOpen)
                  TextField(
                    controller: _search,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: l10n.searchLessons,
                      prefixIcon: BackButton(
                        onPressed: () => setState(() {
                          _searchOpen = false;
                          _search.clear();
                        }),
                      ),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .clearButtonTooltip,
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                    onChanged: (_) => setState(() {}),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.lessonOverview,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.searchLessons,
                        icon: const Icon(Icons.search),
                        onPressed: () => setState(() => _searchOpen = true),
                      ),
                    ],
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
                    for (final (filter, label) in [
                      (_QuizFilter.missed, l10n.missedLessons),
                      (_QuizFilter.unanswered, l10n.unansweredLessons),
                    ])
                      FilterChip(
                        label: Text(label),
                        selected: _quizFilter == filter,
                        onSelected: (selected) => setState(() {
                          _quizFilter = selected ? filter : _QuizFilter.all;
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (showPractice)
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
            ),
          if (showRetry)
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
              child: Text(_emptyMessage(l10n, query)),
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
