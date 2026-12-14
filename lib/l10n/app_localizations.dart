import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @useExistingAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get useExistingAccount;

  /// No description provided for @openRegistration.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get openRegistration;

  /// No description provided for @guestProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Guest answers and bookmarks stay on this device. Sign in to save new ones to your account.'**
  String get guestProgressHint;

  /// No description provided for @accountProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in on another device to see your quiz answers and saved lessons.'**
  String get accountProgressHint;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get enterPassword;

  /// No description provided for @registrationPassword.
  ///
  /// In en, this message translates to:
  /// **'Use 8 to 128 characters for your password.'**
  String get registrationPassword;

  /// No description provided for @incorrectCredentials.
  ///
  /// In en, this message translates to:
  /// **'Check your email and password, then try again.'**
  String get incorrectCredentials;

  /// No description provided for @registrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Check your email address and password to create your account.'**
  String get registrationFailed;

  /// No description provided for @emailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Sign in to continue.'**
  String get emailInUse;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again to save answers to your account.'**
  String get sessionExpired;

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a minute.'**
  String get tooManyAttempts;

  /// No description provided for @accountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the account service. Try again.'**
  String get accountUnavailable;

  /// No description provided for @accountStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the saved session on this device. Try again.'**
  String get accountStorageFailed;

  /// No description provided for @accountNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The account service hasn\'t been configured for this build.'**
  String get accountNotConfigured;

  /// No description provided for @restoreAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Your saved session couldn\'t be restored. You\'re using guest mode for now.'**
  String get restoreAccountFailed;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemLanguage;

  /// No description provided for @unmuteVideo.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteVideo;

  /// No description provided for @muteVideo.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteVideo;

  /// No description provided for @playVideo.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseVideo;

  /// No description provided for @transcript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get transcript;

  /// No description provided for @currentScene.
  ///
  /// In en, this message translates to:
  /// **'Current scene'**
  String get currentScene;

  /// Screen reader label for a transcript scene's start time
  ///
  /// In en, this message translates to:
  /// **'Play from {time}'**
  String playSceneAt(String time);

  /// No description provided for @transcriptLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the transcript.'**
  String get transcriptLoadFailed;

  /// No description provided for @startMiniQuiz.
  ///
  /// In en, this message translates to:
  /// **'Take the mini quiz'**
  String get startMiniQuiz;

  /// No description provided for @replayVideo.
  ///
  /// In en, this message translates to:
  /// **'Replay video'**
  String get replayVideo;

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get nextLesson;

  /// No description provided for @videoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the video.'**
  String get videoLoadFailed;

  /// No description provided for @videoPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the video.'**
  String get videoPlaybackFailed;

  /// No description provided for @videoVolumeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the volume.'**
  String get videoVolumeFailed;

  /// No description provided for @languageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your language preference. Please try again.'**
  String get languageSaveFailed;

  /// No description provided for @science.
  ///
  /// In en, this message translates to:
  /// **'SCIENCE'**
  String get science;

  /// No description provided for @technology.
  ///
  /// In en, this message translates to:
  /// **'TECHNOLOGY'**
  String get technology;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'FINANCE'**
  String get finance;

  /// No description provided for @math.
  ///
  /// In en, this message translates to:
  /// **'MATH'**
  String get math;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'MUSIC'**
  String get music;

  /// No description provided for @geography.
  ///
  /// In en, this message translates to:
  /// **'GEOGRAPHY'**
  String get geography;

  /// No description provided for @skyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why is the sky blue?'**
  String get skyTitle;

  /// No description provided for @skyDescription.
  ///
  /// In en, this message translates to:
  /// **'Sunlight contains many colors. Air molecules scatter blue light more strongly than red light.'**
  String get skyDescription;

  /// No description provided for @apiTitle.
  ///
  /// In en, this message translates to:
  /// **'What is an API?'**
  String get apiTitle;

  /// No description provided for @apiDescription.
  ///
  /// In en, this message translates to:
  /// **'An API allows different software applications to communicate and exchange information.'**
  String get apiDescription;

  /// No description provided for @interestTitle.
  ///
  /// In en, this message translates to:
  /// **'What is compound interest?'**
  String get interestTitle;

  /// No description provided for @interestDescription.
  ///
  /// In en, this message translates to:
  /// **'Compound interest lets you earn returns on both your original money and previous returns.'**
  String get interestDescription;

  /// No description provided for @fractionsTitle.
  ///
  /// In en, this message translates to:
  /// **'How else can you write one half?'**
  String get fractionsTitle;

  /// No description provided for @fractionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow the shaded half of a strip as you divide it into smaller pieces.'**
  String get fractionsDescription;

  /// No description provided for @tempoTitle.
  ///
  /// In en, this message translates to:
  /// **'What is tempo?'**
  String get tempoTitle;

  /// No description provided for @tempoDescription.
  ///
  /// In en, this message translates to:
  /// **'Tap along with the metronome as it speeds up from 60 to 120 beats per minute.'**
  String get tempoDescription;

  /// No description provided for @scaleTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you measure distance on a map?'**
  String get scaleTitle;

  /// No description provided for @scaleDescription.
  ///
  /// In en, this message translates to:
  /// **'Use a scale bar to measure the straight-line distance from a lake to a village.'**
  String get scaleDescription;

  /// No description provided for @testKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Test Your Knowledge'**
  String get testKnowledge;

  /// No description provided for @quizComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Quiz coming soon!'**
  String get quizComingSoon;

  /// No description provided for @swipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe up to learn more ↑'**
  String get swipeHint;

  /// No description provided for @lessonOverview.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessonOverview;

  /// No description provided for @searchLessons.
  ///
  /// In en, this message translates to:
  /// **'Search by title or topic'**
  String get searchLessons;

  /// No description provided for @noMatchingLessons.
  ///
  /// In en, this message translates to:
  /// **'No matching lessons.'**
  String get noMatchingLessons;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson progress'**
  String get lessonProgress;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View progress'**
  String get viewProgress;

  /// No description provided for @continueWithLesson.
  ///
  /// In en, this message translates to:
  /// **'Continue with “{title}”'**
  String continueWithLesson(String title);

  /// No description provided for @practiceRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Answer the remaining question} other{Answer the remaining {count} questions}}'**
  String practiceRemaining(int count);

  /// No description provided for @practiceAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Practice again} other{Practice all {count} questions}}'**
  String practiceAll(int count);

  /// No description provided for @saveLesson.
  ///
  /// In en, this message translates to:
  /// **'Save lesson'**
  String get saveLesson;

  /// No description provided for @removeSavedLesson.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved lessons'**
  String get removeSavedLesson;

  /// No description provided for @savedLessons.
  ///
  /// In en, this message translates to:
  /// **'Saved lessons'**
  String get savedLessons;

  /// No description provided for @startQuizRound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Practice 1 question} other{Practice {count} questions}}'**
  String startQuizRound(int count);

  /// No description provided for @unansweredLessons.
  ///
  /// In en, this message translates to:
  /// **'Unanswered quizzes'**
  String get unansweredLessons;

  /// No description provided for @missedLessons.
  ///
  /// In en, this message translates to:
  /// **'Missed questions'**
  String get missedLessons;

  /// No description provided for @noMistakes.
  ///
  /// In en, this message translates to:
  /// **'You have no missed questions to review.'**
  String get noMistakes;

  /// No description provided for @noSavedMistakes.
  ///
  /// In en, this message translates to:
  /// **'You have no missed questions in your saved lessons.'**
  String get noSavedMistakes;

  /// No description provided for @allLessonsAnswered.
  ///
  /// In en, this message translates to:
  /// **'You’ve answered every lesson’s quiz.'**
  String get allLessonsAnswered;

  /// No description provided for @allSavedLessonsAnswered.
  ///
  /// In en, this message translates to:
  /// **'You’ve answered the quiz for every saved lesson.'**
  String get allSavedLessonsAnswered;

  /// No description provided for @noSavedLessons.
  ///
  /// In en, this message translates to:
  /// **'No saved lessons yet. Tap the bookmark on a lesson to find it here.'**
  String get noSavedLessons;

  /// No description provided for @savedLessonUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update your saved lessons. Try again.'**
  String get savedLessonUpdateFailed;

  /// No description provided for @reviewMistakes.
  ///
  /// In en, this message translates to:
  /// **'Retry missed questions ({count})'**
  String reviewMistakes(int count);

  /// No description provided for @reviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Review · {number}/{total}'**
  String reviewQuestion(int number, int total);

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get nextQuestion;

  /// No description provided for @seeResults.
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get seeResults;

  /// No description provided for @reviewComplete.
  ///
  /// In en, this message translates to:
  /// **'Review complete'**
  String get reviewComplete;

  /// No description provided for @roundAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers this round'**
  String get roundAnswers;

  /// No description provided for @openLessonInFeed.
  ///
  /// In en, this message translates to:
  /// **'Open lesson in feed'**
  String get openLessonInFeed;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String yourAnswer(String answer);

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String correctAnswer(String answer);

  /// No description provided for @reviewScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String reviewScore(int correct, int total);

  /// No description provided for @progressSummary.
  ///
  /// In en, this message translates to:
  /// **'Answered {answered}/{total} · Correct {correct}/{total}'**
  String progressSummary(int answered, int correct, int total);

  /// No description provided for @quizUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get quizUnanswered;

  /// No description provided for @quizAnsweredCorrectly.
  ///
  /// In en, this message translates to:
  /// **'Answered correctly'**
  String get quizAnsweredCorrectly;

  /// No description provided for @quizAnsweredIncorrectly.
  ///
  /// In en, this message translates to:
  /// **'Answered incorrectly'**
  String get quizAnsweredIncorrectly;

  /// No description provided for @retryQuiz.
  ///
  /// In en, this message translates to:
  /// **'Retry Quiz'**
  String get retryQuiz;

  /// No description provided for @savedDataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your saved data.'**
  String get savedDataLoadFailed;

  /// No description provided for @progressSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your answer. Tap an option to try again.'**
  String get progressSaveFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @quizSkyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which color is scattered most strongly by air molecules?'**
  String get quizSkyQuestion;

  /// No description provided for @quizSkyRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get quizSkyRed;

  /// No description provided for @quizSkyBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get quizSkyBlue;

  /// No description provided for @quizSkyGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get quizSkyGreen;

  /// No description provided for @quizSkyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Air molecules scatter shorter wavelengths more strongly, so blue light scatters more than green or red light.'**
  String get quizSkyExplanation;

  /// No description provided for @quizApiQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the main purpose of an API?'**
  String get quizApiQuestion;

  /// No description provided for @quizApiExchange.
  ///
  /// In en, this message translates to:
  /// **'Allow applications to exchange data'**
  String get quizApiExchange;

  /// No description provided for @quizApiBattery.
  ///
  /// In en, this message translates to:
  /// **'Charge a device battery'**
  String get quizApiBattery;

  /// No description provided for @quizApiBrightness.
  ///
  /// In en, this message translates to:
  /// **'Increase screen brightness'**
  String get quizApiBrightness;

  /// No description provided for @quizApiExplanation.
  ///
  /// In en, this message translates to:
  /// **'An API defines how one application can request data from another and read the response.'**
  String get quizApiExplanation;

  /// No description provided for @quizInterestQuestion.
  ///
  /// In en, this message translates to:
  /// **'What does compound interest include?'**
  String get quizInterestQuestion;

  /// No description provided for @quizInterestPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Only the original principal'**
  String get quizInterestPrincipal;

  /// No description provided for @quizInterestDeposits.
  ///
  /// In en, this message translates to:
  /// **'Only new deposits'**
  String get quizInterestDeposits;

  /// No description provided for @quizInterestPrevious.
  ///
  /// In en, this message translates to:
  /// **'Interest earned on previous interest'**
  String get quizInterestPrevious;

  /// No description provided for @quizInterestExplanation.
  ///
  /// In en, this message translates to:
  /// **'Each period’s interest is added to the balance that earns interest in the next period.'**
  String get quizInterestExplanation;

  /// No description provided for @quizFractionsQuestion.
  ///
  /// In en, this message translates to:
  /// **'A strip has eight equal pieces. Which fraction covers half the strip?'**
  String get quizFractionsQuestion;

  /// No description provided for @oneEighth.
  ///
  /// In en, this message translates to:
  /// **'1/8'**
  String get oneEighth;

  /// No description provided for @fourEighths.
  ///
  /// In en, this message translates to:
  /// **'4/8'**
  String get fourEighths;

  /// No description provided for @sixEighths.
  ///
  /// In en, this message translates to:
  /// **'6/8'**
  String get sixEighths;

  /// No description provided for @quizFractionsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Four of the eight equal pieces cover half the strip, so 4/8 equals 1/2.'**
  String get quizFractionsExplanation;

  /// No description provided for @quizTempoQuestion.
  ///
  /// In en, this message translates to:
  /// **'At 120 beats per minute, how many beats do you tap each second?'**
  String get quizTempoQuestion;

  /// No description provided for @oneBeat.
  ///
  /// In en, this message translates to:
  /// **'One beat'**
  String get oneBeat;

  /// No description provided for @twoBeats.
  ///
  /// In en, this message translates to:
  /// **'Two beats'**
  String get twoBeats;

  /// No description provided for @fourBeats.
  ///
  /// In en, this message translates to:
  /// **'Four beats'**
  String get fourBeats;

  /// No description provided for @quizTempoExplanation.
  ///
  /// In en, this message translates to:
  /// **'A minute has 60 seconds. Divide 120 beats by 60 to get two beats per second.'**
  String get quizTempoExplanation;

  /// No description provided for @quizScaleQuestion.
  ///
  /// In en, this message translates to:
  /// **'Each section of a scale bar represents 2 km. How far is a line that spans four sections?'**
  String get quizScaleQuestion;

  /// No description provided for @fourKilometers.
  ///
  /// In en, this message translates to:
  /// **'4 km'**
  String get fourKilometers;

  /// No description provided for @sixKilometers.
  ///
  /// In en, this message translates to:
  /// **'6 km'**
  String get sixKilometers;

  /// No description provided for @eightKilometers.
  ///
  /// In en, this message translates to:
  /// **'8 km'**
  String get eightKilometers;

  /// No description provided for @quizScaleExplanation.
  ///
  /// In en, this message translates to:
  /// **'Four sections at 2 km each give a distance of 4 × 2 = 8 km.'**
  String get quizScaleExplanation;

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizCorrect;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Correct answer:'**
  String get quizWrong;

  /// No description provided for @backToFeed.
  ///
  /// In en, this message translates to:
  /// **'Back to feed'**
  String get backToFeed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
