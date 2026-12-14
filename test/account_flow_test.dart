import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelmind/data/account_service.dart';
import 'package:reelmind/data/quiz_progress_store.dart';
import 'package:reelmind/data/saved_lesson_store.dart';
import 'package:reelmind/main.dart';
import 'package:reelmind/models/learning_reel.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Accounts extends AccountService {
  _Accounts() : super(Uri.parse('http://localhost'));
  AccountSession? current;
  bool expired = false;
  bool failNextSave = false;
  Completer<void>? pendingBookmark;

  @override
  Future<AccountSession?> restore() async => current;

  @override
  Future<AccountSession> authenticate(
    String email,
    String password, {
    required bool register,
  }) async {
    if (!register) throw AccountFailure.credentials;
    return current = AccountSession('test', email, {});
  }

  @override
  Future<void> signOut(AccountSession session) async => current = null;
  @override
  Future<void> forget(String token) async => current = null;

  @override
  Future<void> setLessonSaved(
    AccountSession session,
    LessonId lesson,
    bool saved,
  ) async {
    expect(session, same(current));
    if (expired) throw AccountFailure.expired;
    if (failNextSave) {
      failNextSave = false;
      throw AccountFailure.unavailable;
    }
    await pendingBookmark?.future;
  }

  @override
  Future<void> save(
    AccountSession session,
    LessonId lesson,
    bool correct,
  ) async {
    if (expired) throw AccountFailure.expired;
    if (failNextSave) {
      failNextSave = false;
      throw AccountFailure.unavailable;
    }
    expect(session, same(current));
  }
}

void main() {
  late _Accounts accounts;
  setUp(() {
    accounts = _Accounts();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
    'Registering, restoring and signing out keep guest progress separate',
    (tester) async {
      await QuizProgressStore().save(LessonId.skyColor, isCorrect: true);
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'one@example.test',
      );
      await tester.enterText(find.byType(TextFormField).last, 'test-password');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(
        find.text('Check your email and password, then try again.'),
        findsOneWidget,
      );
      await tester.tap(find.text('New here? Create an account'));
      await tester.enterText(find.byType(TextFormField).last, 'test-password');
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Unanswered'), findsOneWidget);
      await tester.tap(find.text('Test Your Knowledge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Red'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(accounts.current!.results[LessonId.skyColor], false);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();
      expect(find.text('Answered incorrectly'), findsOneWidget);
      await tester.tap(find.byTooltip('Account'));
      await tester.pumpAndSettle();
      expect(find.text('one@example.test'), findsOneWidget);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sign in'), findsOneWidget);
      expect(find.text('Answered correctly'), findsOneWidget);
    },
  );

  testWidgets(
    'An expired session exits the quiz without saving a guest answer',
    (tester) async {
      accounts.current = AccountSession('test', 'one@example.test', {});
      accounts.expired = true;
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test Your Knowledge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sign in'), findsOneWidget);
      expect(find.textContaining('Your session has expired.'), findsOneWidget);
      expect(await QuizProgressStore().load(), isEmpty);
    },
  );

  testWidgets(
    'A retried account bookmark appears in the pending overview and stays separate from guest bookmarks',
    (tester) async {
      final store = SavedLessonStore();
      await store.setSaved(LessonId.apiIntro, true);
      accounts.current = AccountSession('test', 'one@example.test', {});
      accounts.failNextSave = true;
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save lesson'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("Couldn't update your saved lessons"),
        findsOneWidget,
      );
      expect(accounts.current!.savedLessons, isEmpty);
      accounts.pendingBookmark = Completer<void>();
      await tester.tap(find.byTooltip('Save lesson'));
      await tester.pump();
      await tester.tap(find.byTooltip('Lessons'));
      await tester.pump();
      accounts.pendingBookmark!.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved lessons'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, 'Why is the sky blue?'));
      await tester.pumpAndSettle();
      expect(accounts.current!.savedLessons, {LessonId.skyColor});
      expect(await store.load(), {LessonId.apiIntro});

      accounts.expired = true;
      await tester.tap(find.byTooltip('Remove from saved lessons'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Sign in'), findsOneWidget);
      expect(find.byTooltip('Save lesson'), findsOneWidget);
      await tester.tap(find.byTooltip('Lessons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved lessons'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'What is an API?'), findsOneWidget);
    },
  );

  testWidgets(
    'Saved practice uses account bookmarks and keeps submitted answers on exit',
    (tester) async {
      await SavedLessonStore().setSaved(LessonId.skyColor, true);
      final session = AccountSession(
        'test',
        'one@example.test',
        {LessonId.apiIntro: true},
        savedLessons: {LessonId.apiIntro, LessonId.mapScale},
      );
      accounts.current = session;
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();

      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('Lessons'));
      await tester.pumpAndSettle();
      await tap('Saved lessons');
      await tap('Unanswered quizzes');
      expect(find.text('Practice 1 question'), findsOneWidget);
      await tap('Unanswered quizzes');
      await tap('Practice 2 questions');
      await tap('Charge a device battery');
      await tap('Next question');
      await tap('Back to feed');
      expect(session.results, {LessonId.apiIntro: false});
      expect(await QuizProgressStore().load(), isEmpty);
    },
  );

  testWidgets(
    'Progress practice uses account answers and offers one retry when all were missed',
    (tester) async {
      final guest = QuizProgressStore();
      await guest.save(LessonId.skyColor, isCorrect: true);
      final session = AccountSession('test', 'one@example.test', {
        for (final id in LessonId.values)
          if (id != LessonId.skyColor) id: false,
      });
      accounts.current = session;
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('View progress'));
      await tap(find.text('Answer the remaining question'));
      await tap(find.text('Red'));
      await tap(find.text('See results'));
      await tap(find.text('Back to feed'));
      await tap(find.byTooltip('View progress'));
      expect(find.textContaining('Practice all'), findsNothing);
      expect(find.textContaining('Answer the remaining'), findsNothing);
      await tap(
        find.text('Retry missed questions (${LessonId.values.length})'),
      );
      expect(find.text('Review · 1/${LessonId.values.length}'), findsOneWidget);
      expect(session.results[LessonId.skyColor], false);
      expect(await guest.load(), {LessonId.skyColor: true});
    },
  );

  testWidgets(
    'Account review can retry a failed save and resume after an early exit',
    (tester) async {
      final store = QuizProgressStore();
      await store.save(LessonId.musicalTempo, isCorrect: false);
      accounts.current = AccountSession('test', 'one@example.test', {
        LessonId.skyColor: false,
        LessonId.compoundInterest: false,
      });
      await tester.pumpWidget(ReelMindApp(accountService: accounts));
      await tester.pumpAndSettle();

      Future<void> openReview(String entry, int count) async {
        await tester.tap(find.byTooltip(entry));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry missed questions ($count)'));
        await tester.pumpAndSettle();
      }

      await openReview('Lessons', 2);
      accounts.failNextSave = true;
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();
      expect(find.textContaining("Couldn't save your answer"), findsOneWidget);
      expect(find.text('Next question'), findsNothing);
      expect(accounts.current!.results[LessonId.skyColor], false);
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();
      expect(accounts.current!.results[LessonId.skyColor], true);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openReview('View progress', 1);
      expect(find.text('What does compound interest include?'), findsOneWidget);
      expect(find.text('Review · 1/1'), findsOneWidget);
      accounts.failNextSave = true;
      await tester.tap(find.text('Only new deposits'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Interest earned on previous interest'));
      await tester.pumpAndSettle();
      final results = find.text('See results');
      await tester.ensureVisible(results);
      await tester.tap(results);
      await tester.pumpAndSettle();
      expect(find.text('1 of 1 correct'), findsOneWidget);
      expect(find.text('Answers this round'), findsOneWidget);
      final question = find.text('What does compound interest include?');
      await tester.ensureVisible(question);
      await tester.tap(question);
      await tester.pumpAndSettle();
      expect(
        find.text('Your answer: Interest earned on previous interest'),
        findsOneWidget,
      );
      expect(find.textContaining('Only new deposits'), findsNothing);
      final back = find.text('Back to feed');
      await tester.ensureVisible(back);
      await tester.tap(back);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Lessons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Missed questions'));
      await tester.pumpAndSettle();
      expect(
        find.text('You have no missed questions to review.'),
        findsOneWidget,
      );
      expect(await store.load(), {LessonId.musicalTempo: false});
    },
  );
}
