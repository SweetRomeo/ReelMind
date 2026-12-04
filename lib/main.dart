import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'data/account_service.dart';
import 'data/language_preference_store.dart';
import 'data/quiz_data.dart';
import 'data/quiz_progress_store.dart';
import 'data/reel_data.dart';
import 'data/saved_lesson_store.dart';
import 'l10n/app_localizations.dart';
import 'models/learning_reel.dart';
import 'screens/account_screen.dart';
import 'screens/lesson_overview.dart';
import 'screens/lesson_review_screen.dart';
import 'screens/lesson_transcript.dart';
import 'screens/quiz_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/reel_video_player.dart';

void main() {
  runApp(const ReelMindApp());
}

typedef _SavedData = ({
  Map<LessonId, bool> guest,
  Set<LessonId> guestSaved,
  AccountSession? account,
  bool restoreFailed,
});

class ReelMindApp extends StatefulWidget {
  const ReelMindApp({super.key, this.accountService});
  final AccountService? accountService;

  @override
  State<ReelMindApp> createState() => _ReelMindAppState();
}

class _ReelMindAppState extends State<ReelMindApp> {
  final _progressStore = QuizProgressStore();
  final _savedLessonStore = SavedLessonStore();
  final _languageStore = LanguagePreferenceStore();
  late final _accounts = widget.accountService ?? AccountService.configured();
  late Future<_SavedData> _initialResults = _loadSavedData();
  Locale? _selectedLocale;
  bool _isSavingLanguage = false;

  Future<_SavedData> _loadSavedData() async {
    final (locale, results, saved) = await (
      _languageStore.load(),
      _progressStore.load(),
      _savedLessonStore.load(),
    ).wait;
    if (mounted && locale != _selectedLocale) {
      setState(() => _selectedLocale = locale);
    }
    try {
      return (
        guest: results,
        guestSaved: saved,
        account: await _accounts.restore(),
        restoreFailed: false,
      );
    } catch (_) {
      return (
        guest: results,
        guestSaved: saved,
        account: null,
        restoreFailed: true,
      );
    }
  }

  Future<void> _changeLocale(BuildContext context, Locale? locale) async {
    if (_isSavingLanguage || locale == _selectedLocale) return;
    setState(() => _isSavingLanguage = true);
    try {
      await _languageStore.save(locale);
      if (mounted) setState(() => _selectedLocale = locale);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.languageSaveFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingLanguage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReelMind',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      locale: _selectedLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
      ),
      home: FutureBuilder<_SavedData>(
        future: _initialResults,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            final l10n = AppLocalizations.of(context)!;
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.savedDataLoadFailed),
                    TextButton(
                      onPressed: () {
                        setState(() => _initialResults = _loadSavedData());
                      },
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            );
          }

          return VideoFeedScreen(
            selectedLocale: _selectedLocale,
            onLocaleChanged: _isSavingLanguage
                ? null
                : (locale) => _changeLocale(context, locale),
            initialResults: snapshot.requireData.guest,
            initialGuestSaved: snapshot.requireData.guestSaved,
            onGuestLessonSaved: _savedLessonStore.setSaved,
            accounts: _accounts,
            initialAccount: snapshot.requireData.account,
            restoreFailed: snapshot.requireData.restoreFailed,
            onQuizResult: _progressStore.save,
          );
        },
      ),
    );
  }
}

class VideoFeedScreen extends StatefulWidget {
  final AccountService accounts;
  final AccountSession? initialAccount;
  final bool restoreFailed;
  final Locale? selectedLocale;
  final ValueChanged<Locale?>? onLocaleChanged;
  final Map<LessonId, bool> initialResults;
  final Set<LessonId> initialGuestSaved;
  final Future<void> Function(LessonId, bool) onGuestLessonSaved;
  final Future<void> Function(LessonId lessonId, {required bool isCorrect})
  onQuizResult;

  const VideoFeedScreen({
    super.key,
    required this.accounts,
    this.initialAccount,
    this.restoreFailed = false,
    this.selectedLocale,
    required this.onLocaleChanged,
    required this.initialResults,
    required this.initialGuestSaved,
    required this.onGuestLessonSaved,
    required this.onQuizResult,
  });

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> {
  late final _guestResults = Map<LessonId, bool>.of(widget.initialResults);
  late final _guestSaved = Set<LessonId>.of(widget.initialGuestSaved);
  Set<LessonId> get _savedLessons => _account?.savedLessons ?? _guestSaved;
  ({LessonId lesson, Future<void> done})? _pendingBookmark;
  late AccountSession? _account = widget.initialAccount;
  late bool _restoreFailed = widget.restoreFailed;
  Map<LessonId, bool> get _results => _account?.results ?? _guestResults;
  final _pageController = PageController();
  int _activeIndex = 0;
  bool _isOverlayOpen = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    if (widget.restoreFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.restoreAccountFailed),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<T?> _whileFeedPaused<T>(Future<T?> Function() open) async {
    if (_isOverlayOpen) return null;
    setState(() => _isOverlayOpen = true);

    try {
      final pending = _pendingBookmark;
      if (pending != null) {
        final account = _account;
        await pending.done;
        if (!mounted || account != _account) return null;
      }
      return await open();
    } finally {
      if (mounted) {
        setState(() => _isOverlayOpen = false);
      }
    }
  }

  Future<T?> _showFeedSheet<T>(WidgetBuilder builder) => _whileFeedPaused(
    () => showModalBottomSheet<T>(context: context, builder: builder),
  );

  Future<void> _openLessonOverview() => _whileFeedPaused<void>(() async {
    final choice = await showModalBottomSheet<LessonOverviewChoice>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: LessonOverview(
            reels: buildReels(AppLocalizations.of(context)!),
            results: _results,
            savedLessons: _savedLessons,
            activeIndex: _activeIndex,
          ),
        ),
      ),
    );
    await _handleLessonChoice(choice);
  });

  Future<void> _showLessonProgress() async {
    final choice = await showModalBottomSheet<LessonOverviewChoice>(
      context: context,
      isScrollControlled: true,
      builder: (context) => LessonProgressSummary(
        reels: buildReels(AppLocalizations.of(context)!),
        results: _results,
      ),
    );
    await _handleLessonChoice(choice);
  }

  Future<void> _handleLessonChoice(LessonOverviewChoice? choice) async {
    if (!mounted) return;
    final int index;
    switch (choice) {
      case OpenLesson(index: final lessonIndex):
        index = lessonIndex;
      case ReviewLessons(:final lessons):
        final lesson = await Navigator.of(context).push<LessonId>(
          MaterialPageRoute<LessonId>(
            builder: (routeContext) => LessonReviewScreen(
              lessons: lessons,
              onAnswer: (id, correct) => _saveAnswer(routeContext, id, correct),
            ),
          ),
        );
        if (!mounted || lesson == null) return;
        final reels = buildReels(AppLocalizations.of(context)!);
        index = reels.indexWhere((reel) => reel.id == lesson);
      case null:
        return;
    }
    if (index >= 0 && index != _activeIndex) _pageController.jumpToPage(index);
  }

  Future<void> _openAccount() => _whileFeedPaused<void>(
    () => Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AccountScreen(
          service: widget.accounts,
          session: _account,
          restoreFailed: _restoreFailed,
          onChanged: (session) => setState(() {
            _account = session;
            _restoreFailed = false;
          }),
        ),
      ),
    ),
  );

  Future<void> _expireAccount(
    AccountSession account, {
    BuildContext? route,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _account = null);
    if (route != null && route.mounted) Navigator.of(route).pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.sessionExpired)));
    try {
      await widget.accounts.forget(account.token);
    } on AccountFailure {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.accountStorageFailed)),
        );
      }
    }
  }

  Future<void> _toggleBookmark(LessonId lesson) async {
    if (_isOverlayOpen || _pendingBookmark != null) return;
    final write = _writeBookmark(lesson);
    setState(() => _pendingBookmark = (lesson: lesson, done: write));
    try {
      await write;
    } finally {
      if (mounted) setState(() => _pendingBookmark = null);
    }
  }

  Future<void> _writeBookmark(LessonId lesson) async {
    final account = _account;
    final lessons = _savedLessons;
    final save = !lessons.contains(lesson);
    try {
      if (account == null) {
        await widget.onGuestLessonSaved(lesson, save);
      } else {
        await widget.accounts.setLessonSaved(account, lesson, save);
      }
    } catch (error) {
      if (!mounted) return;
      if (error == AccountFailure.expired && account != null) {
        await _expireAccount(account);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.savedLessonUpdateFailed,
            ),
          ),
        );
      }
      return;
    }
    if (mounted) {
      setState(() {
        if (save) {
          lessons.add(lesson);
        } else {
          lessons.remove(lesson);
        }
      });
    }
  }

  Future<void> _saveAnswer(
    BuildContext routeContext,
    LessonId id,
    bool correct,
  ) async {
    final account = _account;
    if (account == null) {
      await widget.onQuizResult(id, isCorrect: correct);
    } else {
      try {
        await widget.accounts.save(account, id, correct);
      } on AccountFailure catch (error) {
        if (error == AccountFailure.expired &&
            mounted &&
            routeContext.mounted) {
          await _expireAccount(account, route: routeContext);
        }
        rethrow;
      }
    }
    if (mounted) {
      setState(() => (account?.results ?? _guestResults)[id] = correct);
    }
  }

  Future<QuizAction?> _openQuiz(List<LearningReel> reels, int index) =>
      _whileFeedPaused<QuizAction>(() async {
        final reel = reels[index];
        final lessonId = reel.id;
        final l10n = AppLocalizations.of(context)!;
        final question = quizForReel(lessonId, l10n);
        final showProgress =
            index == reels.length - 1 ||
            (!_results.containsKey(lessonId) &&
                reels.every(
                  (item) =>
                      item.id == lessonId || _results.containsKey(item.id),
                ));

        // Allow the video widget to receive isActive = false
        // before opening the quiz screen.
        await WidgetsBinding.instance.endOfFrame;

        if (!mounted) return null;

        final action = await Navigator.of(context).push<QuizAction>(
          MaterialPageRoute(
            builder: (context) => QuizScreen(
              question: question,
              nextLabel: showProgress ? l10n.viewProgress : l10n.nextLesson,
              onNext: () => Navigator.pop(
                context,
                showProgress ? QuizAction.viewProgress : QuizAction.nextLesson,
              ),
              hasVideo: reel.videoSource != null,
              onAnswer: (selected) =>
                  _saveAnswer(context, lessonId, question.isCorrect(selected)),
            ),
          ),
        );
        if (!mounted) return null;
        if (action == QuizAction.nextLesson) {
          _pageController.jumpToPage(index + 1);
        } else if (action == QuizAction.viewProgress) {
          await _showLessonProgress();
        }
        return action;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reels = buildReels(l10n);
    final progressSummary = lessonProgressLabel(l10n, reels, _results);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: reels.length,
            onPageChanged: (index) {
              setState(() {
                _activeIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final reel = reels[index];
              return LearningReelCard(
                key: ValueKey(reel.id),
                reel: reel,
                index: index,
                total: reels.length,
                progressSummary: progressSummary,
                onProgressPressed: () =>
                    _whileFeedPaused<void>(_showLessonProgress),
                quizResult: _results[reel.id],
                isSaved: _savedLessons.contains(reel.id),
                isSaving: _pendingBookmark?.lesson == reel.id,
                onSavePressed: _pendingBookmark == null && !_isOverlayOpen
                    ? () => _toggleBookmark(reel.id)
                    : null,
                isActive: index == _activeIndex && !_isOverlayOpen,
                muted: _muted,
                onMuteChanged: (muted) => setState(() => _muted = muted),
                onOverviewPressed: _openLessonOverview,
                onAccountPressed: _openAccount,
                signedIn: _account != null,
                showTranscript: _showFeedSheet<Duration>,
                onQuizPressed: () => _openQuiz(reels, index),
                selectedLocale: widget.selectedLocale,
                onLocaleChanged: widget.onLocaleChanged,
              );
            },
          ),
        ),
      ),
    );
  }
}

class LearningReelCard extends StatefulWidget {
  final LearningReel reel;
  final int index;
  final int total;
  final String progressSummary;
  final VoidCallback onProgressPressed;
  final bool? quizResult;
  final bool isSaved;
  final bool isSaving;
  final VoidCallback? onSavePressed;
  final bool isActive;
  final bool? muted;
  final ValueChanged<bool>? onMuteChanged;
  final Locale? selectedLocale;
  final ValueChanged<Locale?>? onLocaleChanged;
  final VoidCallback onOverviewPressed;
  final VoidCallback? onAccountPressed;
  final bool signedIn;
  final Future<Duration?> Function(WidgetBuilder)? showTranscript;
  final Future<QuizAction?> Function() onQuizPressed;

  const LearningReelCard({
    super.key,
    required this.reel,
    required this.index,
    required this.total,
    required this.progressSummary,
    required this.onProgressPressed,
    required this.quizResult,
    required this.isSaved,
    required this.isSaving,
    required this.onSavePressed,
    required this.isActive,
    this.muted,
    this.onMuteChanged,
    this.selectedLocale,
    required this.onLocaleChanged,
    required this.onOverviewPressed,
    this.onAccountPressed,
    this.signedIn = false,
    this.showTranscript,
    required this.onQuizPressed,
  });

  @override
  State<LearningReelCard> createState() => _LearningReelCardState();
}

class _LearningReelCardState extends State<LearningReelCard> {
  bool _videoCompleted = false;
  final _playbackPosition = ValueNotifier<Duration?>(null);
  int _replayRequest = 0;
  Duration _replayFrom = Duration.zero;

  @override
  void didUpdateWidget(covariant LearningReelCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reel.videoSource != widget.reel.videoSource) {
      _videoCompleted = false;
      // The transcript route can stay open while the system language changes.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playbackPosition.value = null;
      });
    }
  }

  void _replay([Duration from = Duration.zero]) {
    setState(() {
      _replayFrom = from;
      _replayRequest++;
    });
  }

  Future<void> _openTranscript() async {
    final transcript = LessonTranscript(
      lessonId: widget.reel.id,
      playbackPosition: _playbackPosition,
    );
    final from = await widget.showTranscript!((context) => transcript);
    if (mounted && from != null) _replay(from);
  }

  @override
  void dispose() {
    _playbackPosition.dispose();
    super.dispose();
  }

  Future<void> _openQuiz() async {
    final action = await widget.onQuizPressed();
    if (mounted && action == QuizAction.replay) _replay();
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;
    final source = reel.videoSource;
    if (source != null) {
      return ReelVideoPlayer(
        key: ValueKey(source),
        source: source,
        isActive: widget.isActive,
        muted: widget.muted,
        onMuteChanged: widget.onMuteChanged,
        replayRequest: _replayRequest,
        replayFrom: _replayFrom,
        onPlaybackPositionChanged: (position) =>
            _playbackPosition.value = position,
        onCompletionChanged: (completed) =>
            setState(() => _videoCompleted = completed),
        overlayBuilder: _buildOverlay,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [reel.color, const Color(0xFF090D1A)],
            ),
          ),
          child: Center(
            child: Icon(reel.icon, size: 110, color: Colors.white54),
          ),
        ),
        _buildOverlay(context, null),
      ],
    );
  }

  Widget _buildOverlay(BuildContext context, Widget? controls) {
    final reel = widget.reel;
    final l10n = AppLocalizations.of(context)!;
    final isCompact = MediaQuery.sizeOf(context).height < 650;
    final statusColor = switch (widget.quizResult) {
      null => Colors.white70,
      true => AppColors.success,
      false => AppColors.error,
    };

    return Stack(
      fit: StackFit.expand,
      children: [
        // Gradient to keep text readable.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.38, 1.0],
                colors: [
                  Color(0xB3000000),
                  Colors.transparent,
                  Color(0xE6000000),
                ],
              ),
            ),
          ),
        ),

        // Overlay content.
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 24,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'ReelMind',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isCompact ? 20 : 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${widget.index + 1}/${widget.total}'),
                    if (widget.showTranscript != null)
                      IconButton(
                        tooltip: l10n.transcript,
                        onPressed: _openTranscript,
                        icon: const Icon(Icons.article_outlined),
                      ),
                    IconButton(
                      tooltip: l10n.lessonOverview,
                      onPressed: widget.onOverviewPressed,
                      icon: const Icon(Icons.list_alt_outlined),
                    ),
                    if (widget.onAccountPressed != null)
                      IconButton(
                        tooltip: widget.signedIn ? l10n.account : l10n.signIn,
                        onPressed: widget.onAccountPressed,
                        icon: Icon(
                          widget.signedIn
                              ? Icons.account_circle
                              : Icons.person_outline,
                        ),
                      ),
                    PopupMenuButton<String>(
                      key: const Key('language-menu'),
                      tooltip: l10n.language,
                      icon: const Icon(Icons.language),
                      enabled: widget.onLocaleChanged != null,
                      onSelected: (language) {
                        widget.onLocaleChanged?.call(
                          language == 'system' ? null : Locale(language),
                        );
                      },
                      itemBuilder: (context) => [
                        CheckedPopupMenuItem(
                          value: 'system',
                          checked: widget.selectedLocale == null,
                          child: Text(l10n.systemLanguage),
                        ),
                        CheckedPopupMenuItem(
                          value: 'tr',
                          checked: widget.selectedLocale?.languageCode == 'tr',
                          child: const Text('Türkçe'),
                        ),
                        CheckedPopupMenuItem(
                          value: 'en',
                          checked: widget.selectedLocale?.languageCode == 'en',
                          child: const Text('English'),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: List.generate(widget.total, (step) {
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(
                          right: step == widget.total - 1 ? 0 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: step <= widget.index
                              ? AppColors.accent
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    );
                  }),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Tooltip(
                        message: l10n.viewProgress,
                        excludeFromSemantics: true,
                        child: TextButton.icon(
                          onPressed: widget.onProgressPressed,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            textStyle: Theme.of(context).textTheme.labelMedium,
                          ),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.chevron_right, size: 18),
                          label: Text(
                            widget.progressSummary,
                            semanticsLabel:
                                '${l10n.viewProgress}. ${widget.progressSummary}',
                          ),
                        ),
                      ),
                    ),
                    ?controls,
                  ],
                ),

                Expanded(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Chip(
                                  label: Text(reel.category),
                                  backgroundColor: reel.color,
                                ),
                              ),
                              IconButton(
                                tooltip: widget.isSaved
                                    ? l10n.removeSavedLesson
                                    : l10n.saveLesson,
                                onPressed: widget.onSavePressed,
                                icon: widget.isSaving
                                    ? const SizedBox.square(
                                        dimension: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        widget.isSaved
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                      ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Text(
                            reel.title,
                            style: TextStyle(
                              fontSize: isCompact ? 26 : 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            reel.description,
                            style: TextStyle(
                              fontSize: isCompact ? 14 : 16,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 24),

                          Text(
                            quizStatusLabel(l10n, widget.quizResult),
                            style: TextStyle(color: statusColor),
                          ),
                          const SizedBox(height: 8),

                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              onPressed: _openQuiz,
                              icon: const Icon(Icons.psychology_outlined),
                              label: Text(
                                _videoCompleted
                                    ? l10n.startMiniQuiz
                                    : widget.quizResult == null
                                    ? l10n.testKnowledge
                                    : l10n.retryQuiz,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Center(
                            child: _videoCompleted
                                ? TextButton.icon(
                                    onPressed: _replay,
                                    icon: const Icon(Icons.replay),
                                    label: Text(l10n.replayVideo),
                                  )
                                : Text(
                                    l10n.swipeHint,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
