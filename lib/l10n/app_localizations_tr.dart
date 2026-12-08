// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get account => 'Hesap';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get register => 'Hesap oluştur';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get email => 'E-posta adresi';

  @override
  String get password => 'Şifre';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get useExistingAccount => 'Hesabın var mı? Giriş yap';

  @override
  String get openRegistration => 'Hesabın yok mu? Hesap oluştur';

  @override
  String get guestProgressHint =>
      'Misafir olarak verdiğin yanıtlar ve kaydettiğin dersler bu cihazda kalır. Bundan sonrakileri hesabına kaydetmek için giriş yap.';

  @override
  String get accountProgressHint =>
      'Başka bir cihazdan giriş yaptığında test yanıtlarını ve kaydettiğin dersleri görebilirsin.';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi yaz.';

  @override
  String get enterPassword => 'Şifreni yaz.';

  @override
  String get registrationPassword =>
      'Şifren 8 ile 128 karakter arasında olmalı.';

  @override
  String get incorrectCredentials =>
      'E-posta adresini ve şifreni kontrol edip tekrar dene.';

  @override
  String get registrationFailed =>
      'Hesap oluşturmak için e-posta adresini ve şifreni kontrol et.';

  @override
  String get emailInUse =>
      'Bu e-posta adresi zaten kayıtlı. Devam etmek için giriş yap.';

  @override
  String get sessionExpired =>
      'Oturumunun süresi doldu. Yanıtlarını hesabına kaydetmek için yeniden giriş yap.';

  @override
  String get tooManyAttempts =>
      'Çok fazla deneme yaptın. Bir dakika sonra tekrar dene.';

  @override
  String get accountUnavailable => 'Hesap servisine ulaşılamadı. Tekrar dene.';

  @override
  String get accountStorageFailed =>
      'Bu cihazdaki oturum kaydı güncellenemedi. Tekrar dene.';

  @override
  String get accountNotConfigured =>
      'Bu sürümde hesap servisi henüz ayarlanmamış.';

  @override
  String get restoreAccountFailed =>
      'Kayıtlı oturumun açılamadı. Şu anda misafir olarak devam ediyorsun.';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Sistem dili';

  @override
  String get unmuteVideo => 'Sesi aç';

  @override
  String get muteVideo => 'Sesi kapat';

  @override
  String get playVideo => 'Oynat';

  @override
  String get pauseVideo => 'Duraklat';

  @override
  String get transcript => 'Anlatım metni';

  @override
  String get currentScene => 'Kaldığın sahne';

  @override
  String playSceneAt(String time) {
    return '$time konumundan oynat';
  }

  @override
  String get transcriptLoadFailed => 'Anlatım metni yüklenemedi.';

  @override
  String get startMiniQuiz => 'Mini teste geç';

  @override
  String get replayVideo => 'Videoyu tekrar izle';

  @override
  String get nextLesson => 'Sonraki ders';

  @override
  String get videoLoadFailed => 'Video yüklenemedi.';

  @override
  String get videoPlaybackFailed => 'Video oynatılamadı.';

  @override
  String get videoVolumeFailed => 'Ses düzeyi değiştirilemedi.';

  @override
  String get languageSaveFailed =>
      'Dil tercihin kaydedilemedi. Lütfen tekrar dene.';

  @override
  String get science => 'BİLİM';

  @override
  String get technology => 'TEKNOLOJİ';

  @override
  String get finance => 'FİNANS';

  @override
  String get math => 'MATEMATİK';

  @override
  String get music => 'MÜZİK';

  @override
  String get geography => 'COĞRAFYA';

  @override
  String get skyTitle => 'Gökyüzü neden mavidir?';

  @override
  String get skyDescription =>
      'Güneş ışığı farklı renklerden oluşur. Havadaki moleküller mavi ışığı kırmızı ışığa göre daha güçlü saçar.';

  @override
  String get apiTitle => 'API nedir?';

  @override
  String get apiDescription =>
      'API, farklı yazılım uygulamalarının birbiriyle iletişim kurmasını ve bilgi alışverişinde bulunmasını sağlar.';

  @override
  String get interestTitle => 'Bileşik faiz nedir?';

  @override
  String get interestDescription =>
      'Bileşik faiz, hem başlangıçtaki paranız üzerinden hem de önceki dönemlerde kazanılan faizler üzerinden faiz elde edilmesini sağlar.';

  @override
  String get fractionsTitle => 'Bir yarımı başka nasıl yazarız?';

  @override
  String get fractionsDescription =>
      'Şeridi daha küçük parçalara bölerken boyalı yarısını takip et.';

  @override
  String get tempoTitle => 'Tempo nedir?';

  @override
  String get tempoDescription =>
      'Metronom dakikada 60 vuruştan 120 vuruşa hızlanırken parmağınla tempo tut.';

  @override
  String get scaleTitle => 'Haritada mesafe nasıl ölçülür?';

  @override
  String get scaleDescription =>
      'Göl ile köy arasındaki kuş uçuşu mesafeyi ölçek çubuğuyla ölç.';

  @override
  String get testKnowledge => 'Bilgini Test Et';

  @override
  String get quizComingSoon => 'Quiz özelliği yakında!';

  @override
  String get swipeHint => 'Yeni bilgiler için yukarı kaydır ↑';

  @override
  String get lessonOverview => 'Dersler';

  @override
  String get searchLessons => 'Başlık veya konu ara';

  @override
  String get noMatchingLessons => 'Eşleşen ders bulunamadı.';

  @override
  String get lessonProgress => 'Ders ilerlemen';

  @override
  String get viewProgress => 'İlerlememi gör';

  @override
  String continueWithLesson(String title) {
    return '“$title” dersiyle devam et';
  }

  @override
  String practiceRemaining(int count) {
    return 'Kalan $count soruyu çöz';
  }

  @override
  String practiceAll(int count) {
    return 'Tüm soruları tekrar çöz ($count)';
  }

  @override
  String get saveLesson => 'Dersi kaydet';

  @override
  String get removeSavedLesson => 'Kaydedilenlerden kaldır';

  @override
  String get savedLessons => 'Kaydedilenler';

  @override
  String startQuizRound(int count) {
    return 'Test turuna başla ($count soru)';
  }

  @override
  String get unansweredLessons => 'Yanıtlanmamış testler';

  @override
  String get missedLessons => 'Yanlışlarım';

  @override
  String get noMistakes => 'Yanlış yanıtladığın soru yok.';

  @override
  String get noSavedMistakes =>
      'Kaydettiğin derslerde yanlış yanıtladığın soru yok.';

  @override
  String get allLessonsAnswered => 'Tüm derslerin testlerini yanıtladın.';

  @override
  String get allSavedLessonsAnswered =>
      'Kaydettiğin tüm derslerin testlerini yanıtladın.';

  @override
  String get noSavedLessons =>
      'Henüz ders kaydetmedin. Burada görmek istediğin dersin yer imi simgesine dokun.';

  @override
  String get savedLessonUpdateFailed =>
      'Kaydedilen derslerin güncellenemedi. Tekrar dene.';

  @override
  String reviewMistakes(int count) {
    return 'Yanlışları tekrar çöz ($count)';
  }

  @override
  String reviewQuestion(int number, int total) {
    return 'Tekrar · $number/$total';
  }

  @override
  String get nextQuestion => 'Sonraki soru';

  @override
  String get seeResults => 'Sonucu gör';

  @override
  String get reviewComplete => 'Tekrar tamamlandı';

  @override
  String get roundAnswers => 'Bu turdaki yanıtların';

  @override
  String get openLessonInFeed => 'Dersi akışta aç';

  @override
  String yourAnswer(String answer) {
    return 'Yanıtın: $answer';
  }

  @override
  String correctAnswer(String answer) {
    return 'Doğru yanıt: $answer';
  }

  @override
  String reviewScore(int correct, int total) {
    return '$total soruda $correct doğru';
  }

  @override
  String progressSummary(int answered, int correct, int total) {
    return 'Yanıtlanan $answered/$total · Doğru $correct/$total';
  }

  @override
  String get quizUnanswered => 'Yanıtlanmadı';

  @override
  String get quizAnsweredCorrectly => 'Doğru yanıtlandı';

  @override
  String get quizAnsweredIncorrectly => 'Yanlış yanıtlandı';

  @override
  String get retryQuiz => 'Testi Tekrar Çöz';

  @override
  String get savedDataLoadFailed => 'Kayıtlı verilerin yüklenemedi.';

  @override
  String get progressSaveFailed =>
      'Yanıtın kaydedilemedi. Tekrar denemek için bir seçeneğe dokun.';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get quizSkyQuestion =>
      'Hava molekülleri hangi rengi daha güçlü saçar?';

  @override
  String get quizSkyRed => 'Kırmızı';

  @override
  String get quizSkyBlue => 'Mavi';

  @override
  String get quizSkyGreen => 'Yeşil';

  @override
  String get quizSkyExplanation =>
      'Hava molekülleri kısa dalga boylarını daha güçlü saçtığı için mavi ışık, yeşil ve kırmızı ışıktan daha fazla saçılır.';

  @override
  String get quizApiQuestion => 'API\'nin temel amacı nedir?';

  @override
  String get quizApiExchange =>
      'Uygulamaların veri alışverişi yapmasını sağlamak';

  @override
  String get quizApiBattery => 'Cihazın bataryasını şarj etmek';

  @override
  String get quizApiBrightness => 'Ekran parlaklığını artırmak';

  @override
  String get quizApiExplanation =>
      'API, bir uygulamanın başka bir uygulamadan nasıl veri isteyeceğini ve yanıtı nasıl okuyacağını tanımlar.';

  @override
  String get quizInterestQuestion => 'Bileşik faiz neyi kapsar?';

  @override
  String get quizInterestPrincipal => 'Yalnızca başlangıç anaparasını';

  @override
  String get quizInterestDeposits => 'Yalnızca yeni yatırılan parayı';

  @override
  String get quizInterestPrevious =>
      'Önceki faiz kazançları üzerinden kazanılan faizi';

  @override
  String get quizInterestExplanation =>
      'Her dönem kazanılan faiz bakiyeye eklenir ve sonraki dönemde bu tutar da faiz getirir.';

  @override
  String get quizFractionsQuestion =>
      'Sekiz eş parçaya bölünmüş bir şeridin yarısını hangi kesir gösterir?';

  @override
  String get oneEighth => '1/8';

  @override
  String get fourEighths => '4/8';

  @override
  String get sixEighths => '6/8';

  @override
  String get quizFractionsExplanation =>
      'Sekiz eş parçanın dördü şeridin yarısını kaplar. Bu yüzden 4/8 ile 1/2 denktir.';

  @override
  String get quizTempoQuestion =>
      'Dakikada 120 vuruşla tempo tutarken her saniyede kaç vuruş yaparsın?';

  @override
  String get oneBeat => 'Bir vuruş';

  @override
  String get twoBeats => 'İki vuruş';

  @override
  String get fourBeats => 'Dört vuruş';

  @override
  String get quizTempoExplanation =>
      'Bir dakika 60 saniyedir. 120 vuruşu 60\'a böldüğünde saniyede iki vuruş elde edersin.';

  @override
  String get quizScaleQuestion =>
      'Ölçeğin her bölümü 2 km’yi gösteriyor. Dört bölüm uzunluğundaki bir çizgi kaç kilometreyi gösterir?';

  @override
  String get fourKilometers => '4 km';

  @override
  String get sixKilometers => '6 km';

  @override
  String get eightKilometers => '8 km';

  @override
  String get quizScaleExplanation =>
      'Her bölüm 2 km olduğuna göre dört bölüm 4 × 2 = 8 km eder.';

  @override
  String get quizCorrect => 'Doğru!';

  @override
  String get quizWrong => 'Yanlış. Doğru cevap:';

  @override
  String get backToFeed => 'Akışa dön';
}
