import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelmind/data/account_service.dart';
import 'package:reelmind/data/quiz_progress_store.dart';
import 'package:reelmind/main.dart';
import 'package:reelmind/models/learning_reel.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _Accounts extends AccountService {
  _Accounts() : super(Uri.parse('http://localhost'));
  AccountSession? current;
  bool expired = false;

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
  Future<void> save(
    AccountSession session,
    LessonId lesson,
    bool correct,
  ) async {
    if (expired) throw AccountFailure.expired;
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
}
