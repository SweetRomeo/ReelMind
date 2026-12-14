// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get account => 'Account';

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get useExistingAccount => 'Already have an account? Sign in';

  @override
  String get openRegistration => 'New here? Create an account';

  @override
  String get guestProgressHint =>
      'Guest answers and bookmarks stay on this device. Sign in to save new ones to your account.';

  @override
  String get accountProgressHint =>
      'Sign in on another device to see your quiz answers and saved lessons.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get enterPassword => 'Enter your password.';

  @override
  String get registrationPassword =>
      'Use 8 to 128 characters for your password.';

  @override
  String get incorrectCredentials =>
      'Check your email and password, then try again.';

  @override
  String get registrationFailed =>
      'Check your email address and password to create your account.';

  @override
  String get emailInUse =>
      'This email is already registered. Sign in to continue.';

  @override
  String get sessionExpired =>
      'Your session has expired. Sign in again to save answers to your account.';

  @override
  String get tooManyAttempts => 'Too many attempts. Try again in a minute.';

  @override
  String get accountUnavailable =>
      'Couldn\'t reach the account service. Try again.';

  @override
  String get accountStorageFailed =>
      'Couldn\'t update the saved session on this device. Try again.';

  @override
  String get accountNotConfigured =>
      'The account service hasn\'t been configured for this build.';

  @override
  String get restoreAccountFailed =>
      'Your saved session couldn\'t be restored. You\'re using guest mode for now.';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System default';

  @override
  String get unmuteVideo => 'Unmute';

  @override
  String get muteVideo => 'Mute';

  @override
  String get playVideo => 'Play';

  @override
  String get pauseVideo => 'Pause';

  @override
  String get transcript => 'Transcript';

  @override
  String get currentScene => 'Current scene';

  @override
  String playSceneAt(String time) {
    return 'Play from $time';
  }

  @override
  String get transcriptLoadFailed => 'Couldn\'t load the transcript.';

  @override
  String get startMiniQuiz => 'Take the mini quiz';

  @override
  String get replayVideo => 'Replay video';

  @override
  String get nextLesson => 'Next lesson';

  @override
  String get videoLoadFailed => 'Couldn\'t load the video.';

  @override
  String get videoPlaybackFailed => 'Couldn\'t play the video.';

  @override
  String get videoVolumeFailed => 'Couldn\'t change the volume.';

  @override
  String get languageSaveFailed =>
      'Couldn\'t save your language preference. Please try again.';

  @override
  String get science => 'SCIENCE';

  @override
  String get technology => 'TECHNOLOGY';

  @override
  String get finance => 'FINANCE';

  @override
  String get math => 'MATH';

  @override
  String get music => 'MUSIC';

  @override
  String get geography => 'GEOGRAPHY';

  @override
  String get skyTitle => 'Why is the sky blue?';

  @override
  String get skyDescription =>
      'Sunlight contains many colors. Air molecules scatter blue light more strongly than red light.';

  @override
  String get apiTitle => 'What is an API?';

  @override
  String get apiDescription =>
      'An API allows different software applications to communicate and exchange information.';

  @override
  String get interestTitle => 'What is compound interest?';

  @override
  String get interestDescription =>
      'Compound interest lets you earn returns on both your original money and previous returns.';

  @override
  String get fractionsTitle => 'How else can you write one half?';

  @override
  String get fractionsDescription =>
      'Follow the shaded half of a strip as you divide it into smaller pieces.';

  @override
  String get tempoTitle => 'What is tempo?';

  @override
  String get tempoDescription =>
      'Tap along with the metronome as it speeds up from 60 to 120 beats per minute.';

  @override
  String get scaleTitle => 'How do you measure distance on a map?';

  @override
  String get scaleDescription =>
      'Use a scale bar to measure the straight-line distance from a lake to a village.';

  @override
  String get testKnowledge => 'Test Your Knowledge';

  @override
  String get quizComingSoon => 'Quiz coming soon!';

  @override
  String get swipeHint => 'Swipe up to learn more ↑';

  @override
  String get lessonOverview => 'Lessons';

  @override
  String get searchLessons => 'Search by title or topic';

  @override
  String get noMatchingLessons => 'No matching lessons.';

  @override
  String get lessonProgress => 'Lesson progress';

  @override
  String get viewProgress => 'View progress';

  @override
  String continueWithLesson(String title) {
    return 'Continue with “$title”';
  }

  @override
  String practiceRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Answer the remaining $count questions',
      one: 'Answer the remaining question',
    );
    return '$_temp0';
  }

  @override
  String practiceAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Practice all $count questions',
      one: 'Practice again',
    );
    return '$_temp0';
  }

  @override
  String get saveLesson => 'Save lesson';

  @override
  String get removeSavedLesson => 'Remove from saved lessons';

  @override
  String get savedLessons => 'Saved lessons';

  @override
  String startQuizRound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Practice $count questions',
      one: 'Practice 1 question',
    );
    return '$_temp0';
  }

  @override
  String get unansweredLessons => 'Unanswered quizzes';

  @override
  String get missedLessons => 'Missed questions';

  @override
  String get noMistakes => 'You have no missed questions to review.';

  @override
  String get noSavedMistakes =>
      'You have no missed questions in your saved lessons.';

  @override
  String get allLessonsAnswered => 'You’ve answered every lesson’s quiz.';

  @override
  String get allSavedLessonsAnswered =>
      'You’ve answered the quiz for every saved lesson.';

  @override
  String get noSavedLessons =>
      'No saved lessons yet. Tap the bookmark on a lesson to find it here.';

  @override
  String get savedLessonUpdateFailed =>
      'Couldn\'t update your saved lessons. Try again.';

  @override
  String reviewMistakes(int count) {
    return 'Retry missed questions ($count)';
  }

  @override
  String reviewQuestion(int number, int total) {
    return 'Review · $number/$total';
  }

  @override
  String get nextQuestion => 'Next question';

  @override
  String get seeResults => 'See results';

  @override
  String get reviewComplete => 'Review complete';

  @override
  String get roundAnswers => 'Answers this round';

  @override
  String get openLessonInFeed => 'Open lesson in feed';

  @override
  String yourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String correctAnswer(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String reviewScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String progressSummary(int answered, int correct, int total) {
    return 'Answered $answered/$total · Correct $correct/$total';
  }

  @override
  String get quizUnanswered => 'Unanswered';

  @override
  String get quizAnsweredCorrectly => 'Answered correctly';

  @override
  String get quizAnsweredIncorrectly => 'Answered incorrectly';

  @override
  String get retryQuiz => 'Retry Quiz';

  @override
  String get savedDataLoadFailed => 'Couldn\'t load your saved data.';

  @override
  String get progressSaveFailed =>
      'Couldn\'t save your answer. Tap an option to try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get quizSkyQuestion =>
      'Which color is scattered most strongly by air molecules?';

  @override
  String get quizSkyRed => 'Red';

  @override
  String get quizSkyBlue => 'Blue';

  @override
  String get quizSkyGreen => 'Green';

  @override
  String get quizSkyExplanation =>
      'Air molecules scatter shorter wavelengths more strongly, so blue light scatters more than green or red light.';

  @override
  String get quizApiQuestion => 'What is the main purpose of an API?';

  @override
  String get quizApiExchange => 'Allow applications to exchange data';

  @override
  String get quizApiBattery => 'Charge a device battery';

  @override
  String get quizApiBrightness => 'Increase screen brightness';

  @override
  String get quizApiExplanation =>
      'An API defines how one application can request data from another and read the response.';

  @override
  String get quizInterestQuestion => 'What does compound interest include?';

  @override
  String get quizInterestPrincipal => 'Only the original principal';

  @override
  String get quizInterestDeposits => 'Only new deposits';

  @override
  String get quizInterestPrevious => 'Interest earned on previous interest';

  @override
  String get quizInterestExplanation =>
      'Each period’s interest is added to the balance that earns interest in the next period.';

  @override
  String get quizFractionsQuestion =>
      'A strip has eight equal pieces. Which fraction covers half the strip?';

  @override
  String get oneEighth => '1/8';

  @override
  String get fourEighths => '4/8';

  @override
  String get sixEighths => '6/8';

  @override
  String get quizFractionsExplanation =>
      'Four of the eight equal pieces cover half the strip, so 4/8 equals 1/2.';

  @override
  String get quizTempoQuestion =>
      'At 120 beats per minute, how many beats do you tap each second?';

  @override
  String get oneBeat => 'One beat';

  @override
  String get twoBeats => 'Two beats';

  @override
  String get fourBeats => 'Four beats';

  @override
  String get quizTempoExplanation =>
      'A minute has 60 seconds. Divide 120 beats by 60 to get two beats per second.';

  @override
  String get quizScaleQuestion =>
      'Each section of a scale bar represents 2 km. How far is a line that spans four sections?';

  @override
  String get fourKilometers => '4 km';

  @override
  String get sixKilometers => '6 km';

  @override
  String get eightKilometers => '8 km';

  @override
  String get quizScaleExplanation =>
      'Four sections at 2 km each give a distance of 4 × 2 = 8 km.';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizWrong => 'Not quite. Correct answer:';

  @override
  String get backToFeed => 'Back to feed';
}
