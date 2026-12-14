import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelmind/data/quiz_progress_store.dart';
import 'package:reelmind/data/saved_lesson_store.dart';
import 'package:reelmind/main.dart';
import 'package:reelmind/models/learning_reel.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

final class _FailFirstLanguageSave extends InMemorySharedPreferencesAsync {
  _FailFirstLanguageSave() : super.empty();

  bool _failNextWrite = true;

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    if (_failNextWrite) {
      _failNextWrite = false;
      throw StateError('Simulated preference write failure');
    }
    return super.setString(key, value, options);
  }
}

Future<void> selectLanguage(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const Key('language-menu')));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(CheckedPopupMenuItem<String>, label));
  await tester.pumpAndSettle();
}

Future<void> restartApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(const ReelMindApp());
  await tester.pumpAndSettle();
}

void main() {
  final total = LessonId.values.length;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('User can swipe through learning reels', (tester) async {
    // Launch ReelMind.
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    // Check the first educational reel.
    expect(find.text('Why is the sky blue?'), findsOneWidget);

    // Swipe up to the next reel.
    await tester.drag(find.byType(PageView), const Offset(0, -600));

    await tester.pumpAndSettle();

    // Check the second reel.
    expect(find.text('What is an API?'), findsOneWidget);
  });

  testWidgets('User can switch between Turkish and English', (tester) async {
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    // Switch to Turkish.
    await selectLanguage(tester, 'Türkçe');

    expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
    expect(find.text('Bilgini Test Et'), findsOneWidget);
    expect(find.byTooltip('Dersler'), findsOneWidget);

    // Switch back to English.
    await selectLanguage(tester, 'English');

    expect(find.text('Why is the sky blue?'), findsOneWidget);
    expect(find.text('Test Your Knowledge'), findsOneWidget);
  });

  testWidgets('English override and system default survive a restart', (
    tester,
  ) async {
    final dispatcher = tester.platformDispatcher;
    dispatcher.localesTestValue = const [Locale('tr', 'TR')];
    addTearDown(dispatcher.clearLocalesTestValue);

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();
    expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);

    await selectLanguage(tester, 'English');
    await restartApp(tester);
    expect(find.text('Why is the sky blue?'), findsOneWidget);

    await selectLanguage(tester, 'System default');
    expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
    await restartApp(tester);
    expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);

    dispatcher.localesTestValue = const [Locale('en', 'US')];
    await tester.pumpAndSettle();
    expect(find.text('Why is the sky blue?'), findsOneWidget);
  });

  testWidgets(
    'A failed language change keeps the current language and can be retried',
    (tester) async {
      SharedPreferencesAsyncPlatform.instance = _FailFirstLanguageSave();
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();

      await selectLanguage(tester, 'Türkçe');
      expect(find.text('Why is the sky blue?'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);

      await selectLanguage(tester, 'Türkçe');
      expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
      await restartApp(tester);
      expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
    },
  );

  testWidgets('Quiz shows correct and incorrect feedback', (tester) async {
    // Use a realistic mobile screen size.
    await tester.binding.setSurfaceSize(const Size(430, 900));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    // Open the quiz.
    await tester.tap(find.text('Test Your Knowledge'));
    await tester.pumpAndSettle();

    expect(
      find.text('Which color is scattered most strongly by air molecules?'),
      findsOneWidget,
    );

    // Select correct answer.
    await tester.tap(find.text('Blue'));
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);

    // Return to the feed.
    final backButton = find.text('Back to feed');

    await tester.ensureVisible(backButton);
    await tester.pumpAndSettle();

    await tester.tap(backButton);
    await tester.pumpAndSettle();

    expect(find.text('Why is the sky blue?'), findsOneWidget);

    // Reopen quiz and select incorrect answer.
    await tester.tap(find.text('Retry Quiz'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Not quite.'), findsOneWidget);

    // Correct answer should still be visible.
    expect(find.text('Blue'), findsOneWidget);
  });

  testWidgets('Unsubmitted quizzes leave progress unchanged', (tester) async {
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    expect(find.text('Answered 0/$total · Correct 0/$total'), findsOneWidget);
    expect(find.text('Unanswered'), findsOneWidget);
    await tester.tap(find.text('Test Your Knowledge'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Answered 0/$total · Correct 0/$total'), findsOneWidget);
    expect(find.text('Unanswered'), findsOneWidget);
    expect(await QuizProgressStore().load(), isEmpty);
  });

  testWidgets(
    'Restores progress and replaces the same lesson across languages',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({
            'reelmind.quizResult.removed-lesson': true,
          });

      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();
      expect(find.text('Answered 0/$total · Correct 0/$total'), findsOneWidget);

      await tester.tap(find.text('Test Your Knowledge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Answered 1/$total · Correct 1/$total'), findsOneWidget);
      expect(find.text('Answered correctly'), findsOneWidget);

      await selectLanguage(tester, 'Türkçe');

      expect(find.text('Yanıtlanan 1/$total · Doğru 1/$total'), findsOneWidget);
      expect(find.text('Doğru yanıtlandı'), findsOneWidget);

      await tester.tap(find.text('Testi Tekrar Çöz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kırmızı'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Yanıtlanan 1/$total · Doğru 0/$total'), findsOneWidget);
      expect(find.text('Yanlış yanıtlandı'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('Yanıtlanmadı'), findsOneWidget);
      expect(find.text('Yanıtlanan 1/$total · Doğru 0/$total'), findsOneWidget);

      await restartApp(tester);

      expect(find.text('Yanıtlanan 1/$total · Doğru 0/$total'), findsOneWidget);
      expect(find.text('Yanlış yanıtlandı'), findsOneWidget);
      expect(await QuizProgressStore().load(), {LessonId.skyColor: false});
    },
  );

  testWidgets(
    'Turkish search matches title and topic and opens the original feed card',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await restartApp(tester);
      await selectLanguage(tester, 'Türkçe');
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Başlık veya konu ara'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      final search = find.byType(TextField);
      await tester.enterText(search, '  GOKYUZU   BİLİM  ');
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ListTile, 'Gökyüzü neden mavidir?'),
        findsOneWidget,
      );
      expect(find.byType(ListTile), findsOneWidget);
      await tester.enterText(search, 'COGRAFYA   olculur');
      await tester.pumpAndSettle();
      final mapLesson = find.widgetWithText(
        ListTile,
        'Haritada mesafe nasıl ölçülür?',
      );
      expect(find.byType(ListTile), findsOneWidget);
      await tester.ensureVisible(mapLesson);
      await tester.pumpAndSettle();
      expect(tester.getCenter(mapLesson).dy, lessThan(568 - 260));
      await tester.tap(mapLesson);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('$total/$total'), findsOneWidget);
      expect(find.text('Haritada mesafe nasıl ölçülür?'), findsOneWidget);
    },
  );

  testWidgets('Search composes with saved and unanswered practice filters', (
    tester,
  ) async {
    final bookmarks = SavedLessonStore();
    final progress = QuizProgressStore();
    for (final lesson in [
      LessonId.skyColor,
      LessonId.apiIntro,
      LessonId.mapScale,
    ]) {
      await bookmarks.setSaved(lesson, true);
    }
    await progress.save(LessonId.skyColor, isCorrect: false);
    await progress.save(LessonId.compoundInterest, isCorrect: false);
    await restartApp(tester);
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Lessons'));
    await tap(find.byTooltip('Search by title or topic'));
    final field = find.byType(TextField);
    Future<void> search(String value) async {
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }

    await search('science');
    expect(find.text('Retry missed questions (1)'), findsOneWidget);
    expect(find.text('Practice 1 question'), findsNothing);
    await tap(find.text('Saved lessons'));
    await tap(find.text('Unanswered quizzes'));
    expect(find.text('No matching lessons.'), findsOneWidget);
    expect(find.textContaining('Practice '), findsNothing);
    await tap(find.byTooltip('Clear text'));
    expect(find.text('Practice 2 questions'), findsOneWidget);
    await search('geography');
    expect(find.text('Practice 1 question'), findsOneWidget);
    await tap(find.byType(BackButton));
    expect(field, findsNothing);
    expect(find.text('Practice 2 questions'), findsOneWidget);
    await tap(find.byTooltip('Search by title or topic'));
    await search('api');
    await tap(find.text('Practice 1 question'));
    expect(find.text('What is the main purpose of an API?'), findsOneWidget);
    expect(find.text('Review · 1/1'), findsOneWidget);
  });

  testWidgets(
    'Missed questions follow search, saved lessons and the latest answer',
    (tester) async {
      final progress = QuizProgressStore();
      final bookmarks = SavedLessonStore();
      await progress.save(LessonId.skyColor, isCorrect: true);
      await progress.save(LessonId.apiIntro, isCorrect: false);
      await progress.save(LessonId.compoundInterest, isCorrect: false);
      await progress.save(LessonId.mapScale, isCorrect: false);
      for (final id in [
        LessonId.skyColor,
        LessonId.apiIntro,
        LessonId.musicalTempo,
      ]) {
        await bookmarks.setSaved(id, true);
      }
      await restartApp(tester);

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('Lessons'));
      await tap(find.text('Missed questions'));
      expect(find.byType(ListTile), findsNWidgets(3));
      await tap(find.byTooltip('Search by title or topic'));
      await tester.enterText(find.byType(TextField), 'what is');
      await tester.pumpAndSettle();
      expect(find.text('Retry missed questions (2)'), findsOneWidget);
      await tap(find.text('Saved lessons'));
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'What is an API?'), findsOneWidget);
      await tap(find.text('Unanswered quizzes'));
      expect(find.widgetWithText(ListTile, 'What is tempo?'), findsOneWidget);
      expect(find.textContaining('Retry missed'), findsNothing);
      await tap(find.text('Missed questions'));
      expect(find.textContaining('Practice '), findsNothing);
      await tap(find.text('Retry missed questions (1)'));
      expect(find.text('Review · 1/1'), findsOneWidget);
      await tap(find.text('Allow applications to exchange data'));
      await tap(find.text('See results'));
      await tap(find.text('Back to feed'));

      await tap(find.byTooltip('Lessons'));
      await tap(find.text('Saved lessons'));
      await tap(find.text('Missed questions'));
      expect(
        find.text('You have no missed questions in your saved lessons.'),
        findsOneWidget,
      );
      expect(find.textContaining('Retry missed'), findsNothing);
      await tap(find.text('Saved lessons'));
      expect(find.text('Retry missed questions (2)'), findsOneWidget);
      await tap(
        find.widgetWithText(ListTile, 'How do you measure distance on a map?'),
      );
      expect(find.text('$total/$total'), findsOneWidget);
      expect(find.text('Answered incorrectly'), findsOneWidget);
    },
  );

  testWidgets('Search starts a quiz round with the matching unsaved lessons', (
    tester,
  ) async {
    final progress = QuizProgressStore();
    await progress.save(LessonId.skyColor, isCorrect: false);
    await progress.save(LessonId.apiIntro, isCorrect: false);
    await restartApp(tester);

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Lessons'));
    await tap(find.byTooltip('Search by title or topic'));
    final search = find.byType(TextField);
    await tester.enterText(search, '   ');
    await tester.pumpAndSettle();
    expect(find.textContaining('Practice '), findsNothing);
    expect(find.text('Retry missed questions (2)'), findsOneWidget);

    await tester.enterText(search, 'What is');
    await tester.pumpAndSettle();
    expect(find.text('Retry missed questions (1)'), findsOneWidget);
    await tap(find.text('Practice 3 questions'));
    expect(find.text('Review · 1/3'), findsOneWidget);
    await tap(find.text('Allow applications to exchange data'));
    await tap(find.text('Next question'));
    expect(find.text('Review · 2/3'), findsOneWidget);
    await tap(find.text('Interest earned on previous interest'));
    await tap(find.text('Next question'));
    expect(find.text('Review · 3/3'), findsOneWidget);
    await tap(find.text('Two beats'));
    await tap(find.text('See results'));
    expect(find.text('3 of 3 correct'), findsOneWidget);
    expect(await progress.load(), {
      LessonId.skyColor: false,
      LessonId.apiIntro: true,
      LessonId.compoundInterest: true,
      LessonId.musicalTempo: true,
    });
    expect(await SavedLessonStore().load(), isEmpty);
  });

  testWidgets('Lesson list shows saved results and jumps to a lesson', (
    tester,
  ) async {
    final store = QuizProgressStore();
    await store.save(LessonId.skyColor, isCorrect: true);
    await store.save(LessonId.apiIntro, isCorrect: false);

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lessons'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));

    expect(inSheet('Answered correctly'), findsOneWidget);
    expect(inSheet('Answered incorrectly'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'What is compound interest?'),
        matching: find.text('Unanswered'),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ListTile>(
            find.ancestor(
              of: inSheet('Why is the sky blue?'),
              matching: find.byType(ListTile),
            ),
          )
          .selected,
      isTrue,
    );

    await tester.tap(inSheet('What is an API?'));
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    expect(find.text('What is an API?'), findsOneWidget);
    expect(find.text('2/$total'), findsOneWidget);
    expect(find.text('Answered incorrectly'), findsOneWidget);

    await tester.tap(find.byTooltip('Lessons'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(sheet)).pop();
    await tester.pumpAndSettle();

    expect(find.text('2/$total'), findsOneWidget);
  });

  testWidgets(
    'Guest bookmarks survive restart and open the original lesson across languages',
    (tester) async {
      await restartApp(tester);
      await tester.tap(find.byTooltip('Lessons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved lessons'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No saved lessons yet'), findsOneWidget);
      await tester.tap(find.text('Saved lessons'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'What is an API?'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save lesson'));
      await tester.pumpAndSettle();
      await selectLanguage(tester, 'Türkçe');
      await restartApp(tester);
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydedilenler'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget);
      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      expect(find.text('2/$total'), findsOneWidget);
      await tester.tap(find.byTooltip('Kaydedilenlerden kaldır'));
      await tester.pumpAndSettle();
      await restartApp(tester);
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydedilenler'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Henüz ders kaydetmedin'), findsOneWidget);
      expect(await QuizProgressStore().load(), isEmpty);
    },
  );

  testWidgets(
    'Unanswered and saved filters intersect and reflect a new answer',
    (tester) async {
      final progress = QuizProgressStore();
      final bookmarks = SavedLessonStore();
      for (final id in LessonId.values) {
        if (id != LessonId.apiIntro && id != LessonId.musicalTempo) {
          await progress.save(id, isCorrect: id != LessonId.skyColor);
        }
      }
      await bookmarks.setSaved(LessonId.skyColor, true);
      await bookmarks.setSaved(LessonId.apiIntro, true);
      await restartApp(tester);

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('Lessons'));
      await tap(find.text('Unanswered quizzes'));
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.widgetWithText(ListTile, 'What is tempo?'), findsOneWidget);
      expect(find.text('Practice 2 questions'), findsOneWidget);
      expect(find.text('Retry missed questions (1)'), findsNothing);
      await tap(find.text('Saved lessons'));
      expect(find.byType(ListTile), findsOneWidget);
      await tap(find.widgetWithText(ListTile, 'What is an API?'));
      expect(find.text('2/$total'), findsOneWidget);

      await selectLanguage(tester, 'Türkçe');
      await tap(find.text('Bilgini Test Et'));
      await tap(find.text('Cihazın bataryasını şarj etmek'));
      await tap(find.text('Akışa dön'));
      await tap(find.byTooltip('Dersler'));
      await tap(find.text('Kaydedilenler'));
      await tap(find.text('Yanıtlanmamış testler'));
      expect(
        find.text('Kaydettiğin tüm derslerin testlerini yanıtladın.'),
        findsOneWidget,
      );
      await tap(find.text('Kaydedilenler'));
      expect(find.byType(ListTile), findsOneWidget);
      await tap(find.text('Test turuna başla (1 soru)'));
      expect(find.text('Tekrar · 1/1'), findsOneWidget);
      await tap(find.text('İki vuruş'));
      await tap(find.text('Sonucu gör'));
      await tap(find.text('Akışa dön'));
      await tap(find.byTooltip('Dersler'));
      await tap(find.text('Yanıtlanmamış testler'));
      expect(find.text('Tüm derslerin testlerini yanıtladın.'), findsOneWidget);
      await tap(find.text('Yanıtlanmamış testler'));
      expect(find.text('Yanlışları tekrar çöz (2)'), findsOneWidget);
    },
  );

  testWidgets(
    'Saved quiz practice follows the filtered list and retries only missed questions',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bookmarks = SavedLessonStore();
      final progress = QuizProgressStore();
      // Bookmarks can be added in a different order than the lessons in the feed.
      for (final lesson in [
        LessonId.mapScale,
        LessonId.skyColor,
        LessonId.apiIntro,
      ]) {
        await bookmarks.setSaved(lesson, true);
      }
      await progress.save(LessonId.skyColor, isCorrect: true);
      await progress.save(LessonId.musicalTempo, isCorrect: false);
      await restartApp(tester);
      await selectLanguage(tester, 'Türkçe');

      Future<void> tap(String label) async {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tap('Kaydedilenler');
      expect(find.text('Test turuna başla (3 soru)'), findsOneWidget);
      await tap('Yanıtlanmamış testler');
      await tap('Test turuna başla (2 soru)');
      expect(find.text('Tekrar · 1/2'), findsOneWidget);
      await tap('Cihazın bataryasını şarj etmek');
      await tap('Sonraki soru');
      expect(find.text('Tekrar · 2/2'), findsOneWidget);
      await tap('8 km');
      await tap('Sonucu gör');
      expect(find.text('2 soruda 1 doğru'), findsOneWidget);
      expect(find.text('Bu turdaki yanıtların'), findsOneWidget);
      final questions = tester.widgetList<ExpansionTile>(
        find.byType(ExpansionTile),
      );
      expect(questions.map((tile) => (tile.title as Text).data), [
        "API'nin temel amacı nedir?",
        'Ölçeğin her bölümü 2 km’yi gösteriyor. Dört bölüm uzunluğundaki bir çizgi kaç kilometreyi gösterir?',
      ]);
      await tap("API'nin temel amacı nedir?");
      expect(
        find.text('Yanıtın: Cihazın bataryasını şarj etmek'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Doğru yanıt: Uygulamaların veri alışverişi yapmasını sağlamak',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('başka bir uygulamadan nasıl veri isteyeceğini'),
        findsOneWidget,
      );
      await tap('Yanlışları tekrar çöz (1)');
      await tap('Uygulamaların veri alışverişi yapmasını sağlamak');
      await tap('Sonucu gör');
      expect(find.text('1 soruda 1 doğru'), findsOneWidget);
      expect(find.byType(ExpansionTile), findsOneWidget);
      await tap("API'nin temel amacı nedir?");
      expect(
        find.text('Yanıtın: Uygulamaların veri alışverişi yapmasını sağlamak'),
        findsOneWidget,
      );
      expect(find.textContaining('Cihazın bataryasını'), findsNothing);
      expect(find.textContaining('Doğru yanıt:'), findsNothing);
      await tap('Akışa dön');
      expect(await progress.load(), {
        LessonId.skyColor: true,
        LessonId.apiIntro: true,
        LessonId.mapScale: true,
        LessonId.musicalTempo: false,
      });
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tap('Kaydedilenler');
      await tap('Yanıtlanmamış testler');
      expect(find.textContaining('Test turuna başla'), findsNothing);
      expect(
        find.text('Kaydettiğin tüm derslerin testlerini yanıtladın.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Opening an answer shows its lesson in the full feed', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final progress = QuizProgressStore();
    await progress.save(LessonId.apiIntro, isCorrect: false);
    await progress.save(LessonId.mapScale, isCorrect: false);
    await restartApp(tester);
    await selectLanguage(tester, 'Türkçe');

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Dersler'));
    await tap(find.text('Yanlışları tekrar çöz (2)'));
    await tap(find.text('Uygulamaların veri alışverişi yapmasını sağlamak'));
    await tap(find.text('Sonraki soru'));
    await tap(find.text('6 km'));
    await tap(find.text('Sonucu gör'));
    expect(find.text('2 soruda 1 doğru'), findsOneWidget);

    await tap(find.text("API'nin temel amacı nedir?"));
    final mapQuestion = find.textContaining('Ölçeğin her bölümü');
    await tap(mapQuestion);
    final mapAnswer = find.ancestor(
      of: mapQuestion,
      matching: find.byType(ExpansionTile),
    );
    await tap(
      find.descendant(of: mapAnswer, matching: find.text('Dersi akışta aç')),
    );

    expect(find.text('Haritada mesafe nasıl ölçülür?'), findsOneWidget);
    expect(find.text('$total/$total'), findsOneWidget);
    expect(find.text('Yanlış yanıtlandı'), findsOneWidget);
    expect(await progress.load(), {
      LessonId.apiIntro: true,
      LessonId.mapScale: false,
    });
  });

  testWidgets(
    'Progress practice resumes unanswered questions and unlocks a full round',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = QuizProgressStore();
      for (final id in LessonId.values) {
        if (id != LessonId.apiIntro && id != LessonId.mapScale) {
          await store.save(id, isCorrect: id != LessonId.skyColor);
        }
      }
      await restartApp(tester);

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.byTooltip('View progress'));
      expect(find.text('Retry missed questions (1)'), findsOneWidget);
      expect(find.textContaining('Practice all'), findsNothing);
      await tap(find.text('Answer the remaining 2 questions'));
      expect(find.text('Review · 1/2'), findsOneWidget);
      await tap(find.text('Charge a device battery'));
      await tap(find.text('Next question'));
      expect(find.text('Review · 2/2'), findsOneWidget);
      await tap(find.text('Back to feed'));
      await restartApp(tester);

      await tap(find.byTooltip('View progress'));
      expect(find.text('Retry missed questions (2)'), findsOneWidget);
      await tap(find.text('Answer the remaining question'));
      expect(find.text('Review · 1/1'), findsOneWidget);
      await tap(find.text('8 km'));
      await tap(find.text('See results'));
      await tap(find.text('Back to feed'));

      await tap(find.byTooltip('View progress'));
      expect(find.textContaining('Answer the remaining'), findsNothing);
      expect(find.text('Retry missed questions (2)'), findsOneWidget);
      await tap(find.text('Practice all $total questions'));
      expect(find.text('Review · 1/$total'), findsOneWidget);
      await tap(find.text('Blue'));
      await tap(find.text('Next question'));
      expect(find.text('What is the main purpose of an API?'), findsOneWidget);
      await tap(find.text('Back to feed'));
      expect(await store.load(), {
        for (final id in LessonId.values) id: id != LessonId.apiIntro,
      });
    },
  );

  testWidgets(
    'Progress links a skipped quiz and counts the out-of-order finish',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = QuizProgressStore();
      for (final id in LessonId.values) {
        if (id != LessonId.apiIntro && id != LessonId.mapScale) {
          await store.save(id, isCorrect: true);
        }
      }
      await restartApp(tester);
      await selectLanguage(tester, 'Türkçe');
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      final map = find.widgetWithText(
        ListTile,
        'Haritada mesafe nasıl ölçülür?',
      );
      await tester.scrollUntilVisible(
        map.hitTestable(),
        100,
        scrollable: find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(map);
      await tester.pumpAndSettle();

      Future<void> tap(String label) async {
        final button = find.text(label);
        if (button.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
        }
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap('Bilgini Test Et');
      expect(find.text('İlerlememi gör'), findsNothing);
      await tap('8 km');
      await tap('İlerlememi gör');
      final sheet = find.byType(BottomSheet);
      Finder summary(String label) =>
          find.descendant(of: sheet, matching: find.text(label));
      expect(
        summary('Yanıtlanan ${total - 1}/$total · Doğru ${total - 1}/$total'),
        findsOneWidget,
      );
      expect(summary('Kalan 1 soruyu çöz'), findsOneWidget);
      await tap('“API nedir?” dersiyle devam et');
      expect(find.text('2/$total'), findsOneWidget);
      await tap('Bilgini Test Et');
      await tap('Uygulamaların veri alışverişi yapmasını sağlamak');
      await tap('İlerlememi gör');
      expect(
        summary('Yanıtlanan $total/$total · Doğru $total/$total'),
        findsOneWidget,
      );
      expect(find.textContaining('dersiyle devam et'), findsNothing);
      expect(find.textContaining('Yanlışları tekrar çöz'), findsNothing);
      expect(summary('Tüm soruları tekrar çöz ($total)'), findsOneWidget);
      await tap('Akışa dön');
      expect(find.text('2/$total'), findsOneWidget);
    },
  );

  testWidgets('Feed does not overflow on small phones', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    expect(find.text('Why is the sky blue?'), findsOneWidget);

    await tester.tap(find.byTooltip('Lessons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('What is compound interest?'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Transcript'));
    await tester.pumpAndSettle();
    final finalScene = find.textContaining('plus ten on last year');
    await tester.ensureVisible(finalScene);
    await tester.pumpAndSettle();
    expect(finalScene.hitTestable(), findsOneWidget);
    // The video platform is unavailable here. The transcript stays readable.
    await tester.tap(finalScene);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    expect(find.text('Current scene'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Turkish review retries only the latest incorrect answers', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = QuizProgressStore();
    await store.save(LessonId.skyColor, isCorrect: false);
    await store.save(LessonId.apiIntro, isCorrect: true);
    await store.save(LessonId.musicalTempo, isCorrect: false);
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();
    await selectLanguage(tester, 'Türkçe');
    await tester.tap(find.byTooltip('Dersler'));
    await tester.pumpAndSettle();
    final apiLesson = find.widgetWithText(ListTile, 'API nedir?');
    await tester.ensureVisible(apiLesson);
    await tester.tap(apiLesson);
    await tester.pumpAndSettle();
    expect(find.text('API nedir?'), findsOneWidget);

    Future<void> tap(String text) async {
      final target = find.text(text);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Dersler'));
    await tester.pumpAndSettle();
    await tap('Yanlışları tekrar çöz (2)');
    expect(find.text('Tekrar · 1/2'), findsOneWidget);
    await tap('Mavi');
    await tap('Sonraki soru');
    expect(find.text('Tekrar · 2/2'), findsOneWidget);
    await tap('Bir vuruş');
    await tap('Sonucu gör');
    expect(find.text('2 soruda 1 doğru'), findsOneWidget);
    await tap('Yanlışları tekrar çöz (1)');
    expect(find.text('Tekrar · 1/1'), findsOneWidget);
    await tap('İki vuruş');
    await tap('Sonucu gör');
    expect(find.text('1 soruda 1 doğru'), findsOneWidget);
    expect(find.textContaining('Yanlışları tekrar çöz'), findsNothing);
    await tap('Akışa dön');
    expect(find.text('API nedir?'), findsOneWidget);
    await restartApp(tester);
    await tester.tap(find.byTooltip('Dersler'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yanlışları tekrar çöz'), findsNothing);
    await tap('Yanlışlarım');
    expect(find.text('Yanlış yanıtladığın soru yok.'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    await tap('Yanlışlarım');
    expect(find.widgetWithText(ListTile, 'API nedir?'), findsOneWidget);
    expect(await store.load(), {
      LessonId.skyColor: true,
      LessonId.apiIntro: true,
      LessonId.musicalTempo: true,
    });
    expect(tester.takeException(), isNull);
  });
}
