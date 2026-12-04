import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelmind/widgets/reel_video_player.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:reelmind/main.dart';
import 'package:reelmind/l10n/app_localizations.dart';
import 'package:reelmind/models/video_source.dart';

class FakeVideoPlatform extends VideoPlayerPlatform {
  final calls = <String>[];
  final playingIds = <int>{};
  final volumes = <int, double>{};
  final positions = <int, Duration>{};
  final seeks = <(int, Duration)>[];
  final _streams = <int, StreamController<VideoEvent>>{};
  int _nextId = 1;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = _nextId++;
    // Keep asynchronous cancellation on the widget test's clock.
    final stream = StreamController<VideoEvent>(onCancel: () async {});
    _streams[id] = stream;

    stream.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: Duration(seconds: 30),
        size: Size(1280, 720),
      ),
    );

    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    return _streams[playerId]!.stream;
  }

  @override
  Future<void> play(int playerId) async {
    calls.add('play');
    playingIds.add(playerId);
  }

  @override
  Future<void> pause(int playerId) async {
    calls.add('pause');
    playingIds.remove(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  void completeVideo(int playerId) {
    _streams[playerId]!.add(VideoEvent(eventType: VideoEventType.completed));
  }

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    positions[playerId] = position;
    seeks.add((playerId, position));
  }

  @override
  Future<void> setVolume(int playerId, double volume) async {
    volumes[playerId] = volume;
  }

  void pauseFromSystem(int playerId) {
    playingIds.remove(playerId);
    _streams[playerId]!.add(
      VideoEvent(
        eventType: VideoEventType.isPlayingStateUpdate,
        isPlaying: false,
      ),
    );
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async {
    return positions[playerId] ?? Duration.zero;
  }

  @override
  Widget buildView(int playerId) {
    return const SizedBox.expand();
  }

  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
    playingIds.remove(playerId);

    await _streams.remove(playerId)?.close();
  }
}

void main() {
  late FakeVideoPlatform fake;
  late VideoPlayerPlatform originalPlatform;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    originalPlatform = VideoPlayerPlatform.instance;
    fake = FakeVideoPlatform();
    VideoPlayerPlatform.instance = fake;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = originalPlatform;
  });

  Future<void> showPlayer(WidgetTester tester, bool isActive) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReelVideoPlayer(
            source: const VideoSource.network('https://example.com/test.mp4'),
            isActive: isActive,
          ),
        ),
      ),
    );

    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  testWidgets('Active reel starts and pauses correctly', (tester) async {
    await showPlayer(tester, true);

    expect(fake.calls, contains('play'));
    final player = fake.playingIds.single;
    expect(fake.volumes[player], 0);
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pump();
    expect(fake.volumes[player], 1);

    await showPlayer(tester, false);

    expect(fake.calls, contains('pause'));

    final playCount = fake.calls.where((call) => call == 'play').length;

    await showPlayer(tester, true);

    expect(
      fake.calls.where((call) => call == 'play').length,
      greaterThan(playCount),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Inactive reel does not autoplay', (tester) async {
    await showPlayer(tester, false);

    expect(fake.calls, isNot(contains('play')));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
    'Reading the transcript preserves playback and follows the lesson language',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();
      final player = fake.playingIds.single;
      await tester.tap(find.byTooltip('Unmute'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Transcript'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sunlight looks white'), findsOneWidget);
      expect(find.text('0:17'), findsOneWidget);
      expect(fake.playingIds, isEmpty);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(fake.playingIds, {player});
      expect(fake.volumes[player], 1);
      expect(fake.seeks, isEmpty);

      await tester.drag(find.byType(PageView), const Offset(0, -700));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language-menu')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Türkçe'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Duraklat'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Anlatım metni'));
      await tester.pumpAndSettle();
      expect(find.text('0:19'), findsOneWidget);
      expect(find.textContaining('arayüze API denir'), findsOneWidget);
      expect(find.textContaining('Sunlight looks white'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(fake.playingIds, isEmpty);
      expect(find.byTooltip('Oynat'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Transcript selections play the requested scene, including after completion',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();
      final player = fake.playingIds.single;

      Future<void> selectScene(
        String time,
        int seconds, {
        required String current,
      }) async {
        await tester.tap(find.byTooltip('Transcript'));
        await tester.pumpAndSettle();
        expect(fake.playingIds, isEmpty);
        final currentScene = find.widgetWithText(ListTile, 'Current scene');
        expect(currentScene, findsOneWidget);
        expect(
          find.descendant(of: currentScene, matching: find.text(current)),
          findsOneWidget,
        );
        expect(tester.widget<ListTile>(currentScene).selected, isTrue);
        final timestamp = find.text(time);
        await tester.ensureVisible(timestamp);
        await tester.pumpAndSettle();
        final previousSeeks = fake.seeks.length;
        await tester.tap(timestamp);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(fake.seeks.skip(previousSeeks), [
          (player, Duration(seconds: seconds)),
        ]);
        expect(fake.playingIds, {player});
      }

      fake.positions[player] = const Duration(milliseconds: 7999);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await selectScene('0:17', 17, current: '0:00');
      expect(fake.volumes[player], 0);
      await tester.tap(find.byTooltip('Unmute'));
      await tester.pumpAndSettle();
      await selectScene('0:17', 17, current: '0:17');
      expect(fake.volumes[player], 1);

      fake.completeVideo(player);
      await tester.pumpAndSettle();
      await selectScene('0:08', 8, current: '0:17');
      expect(find.text('Take the mini quiz'), findsNothing);
      fake.completeVideo(player);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Replay video'));
      await tester.pumpAndSettle();
      expect(fake.seeks.last, (player, Duration.zero));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'A scene selected after a system language change plays the new video',
    (tester) async {
      final dispatcher = tester.platformDispatcher;
      dispatcher.localesTestValue = const [Locale('en')];
      addTearDown(dispatcher.clearLocalesTestValue);
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();
      final englishPlayer = fake.playingIds.single;
      await tester.tap(find.byTooltip('Transcript'));
      await tester.pumpAndSettle();
      dispatcher.localesTestValue = const [Locale('tr')];
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Kaldığın sahne'), findsOneWidget);
      final scene = find.textContaining('Güneş ışığı atmosfere girince');
      await tester.ensureVisible(scene);
      await tester.pumpAndSettle();
      await tester.tap(scene);
      await tester.pumpAndSettle();
      final turkishPlayer = fake.playingIds.single;
      expect(turkishPlayer, isNot(englishPlayer));
      expect(fake.seeks.last, (turkishPlayer, const Duration(seconds: 8)));
      expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'The feed progress counter pauses playback and opens the first unanswered lesson',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Dersler'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'API nedir?'));
      await tester.pumpAndSettle();
      expect(find.text('API nedir?'), findsOneWidget);
      await tester.tap(find.byTooltip('Duraklat'));
      await tester.pumpAndSettle();
      expect(fake.playingIds, isEmpty);
      await tester.tap(find.byTooltip('Oynat'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sesi aç'));
      await tester.pumpAndSettle();
      final apiPlayer = fake.playingIds.single;

      final counter = find.byTooltip('İlerlememi gör');
      await tester.tap(counter);
      await tester.pumpAndSettle();
      expect(find.text('Ders ilerlemen'), findsOneWidget);
      expect(find.textContaining('Yanlışları tekrar çöz'), findsNothing);
      expect(fake.playingIds, isEmpty);
      await tester.tap(find.text('Akışa dön'));
      await tester.pumpAndSettle();
      expect(fake.playingIds, {apiPlayer});
      expect(fake.volumes[apiPlayer], 1);

      await tester.tap(counter);
      await tester.pumpAndSettle();
      await tester.tap(find.text('“Gökyüzü neden mavidir?” dersiyle devam et'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Gökyüzü neden mavidir?'), findsOneWidget);
      expect(fake.playingIds.single, isNot(apiPlayer));
      expect(fake.volumes[fake.playingIds.single], 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Quiz pauses video and returning resumes playback', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    // API videosunun olduğu ikinci karta geç.
    await tester.drag(find.byType(PageView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text('What is an API?'), findsOneWidget);
    expect(fake.playingIds, hasLength(1));
    final apiPlayer = fake.playingIds.single;
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Your Knowledge'));
    await tester.pumpAndSettle();

    expect(fake.playingIds, isEmpty);

    await tester.tap(find.text('Allow applications to exchange data'));
    await tester.pumpAndSettle();

    final backButton = find.text('Back to feed');
    await tester.ensureVisible(backButton);
    await tester.pumpAndSettle();

    await tester.tap(backButton);
    await tester.pumpAndSettle();

    expect(fake.playingIds, {apiPlayer});
    expect(fake.volumes[apiPlayer], 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Completed videos wait for replay or quiz and advance by lesson',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ReelMindApp());
      await tester.pumpAndSettle();

      Future<void> tapLabel(String label) async {
        final button = find.text(label);
        if (button.hitTestable().evaluate().isEmpty) {
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
        }
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      final sky = fake.playingIds.single;
      await tester.tap(find.byTooltip('Unmute'));
      await tester.pumpAndSettle();
      fake.completeVideo(sky);
      await tester.pumpAndSettle();
      expect(fake.playingIds, isEmpty);
      expect(find.text('Take the mini quiz'), findsOneWidget);
      await tapLabel('Replay video');
      expect(fake.seeks.last, (sky, Duration.zero));
      expect(fake.playingIds, {sky});
      expect(fake.volumes[sky], 1);

      fake.completeVideo(sky);
      await tester.pumpAndSettle();
      await tapLabel('Take the mini quiz');
      await tapLabel('Back to feed');
      expect(fake.playingIds, isEmpty);
      await tapLabel('Take the mini quiz');
      await tapLabel('Red');
      expect(find.textContaining('shorter wavelengths'), findsOneWidget);
      await tapLabel('Replay video');
      expect(fake.seeks.last, (sky, Duration.zero));
      expect(fake.playingIds, {sky});

      await tapLabel('Retry Quiz');
      await tapLabel('Blue');
      expect(find.text('Replay video'), findsNothing);
      await tapLabel('Next lesson');
      expect(find.text('What is an API?'), findsOneWidget);
      expect(fake.playingIds.single, isNot(sky));
      expect(fake.volumes[fake.playingIds.single], 1);
      await tapLabel('Test Your Knowledge');
      await tapLabel('Allow applications to exchange data');
      await tapLabel('Next lesson');
      expect(find.text('What is compound interest?'), findsOneWidget);
      final finance = fake.playingIds.single;
      expect(fake.volumes[finance], 1);
      fake.completeVideo(finance);
      await tester.pumpAndSettle();
      expect(fake.playingIds, isEmpty);
      await tapLabel('Take the mini quiz');
      await tapLabel('Only new deposits');
      expect(find.text('Replay video'), findsOneWidget);
      await tapLabel('Next lesson');
      expect(find.text('How else can you write one half?'), findsOneWidget);
      await tapLabel('Test Your Knowledge');
      await tapLabel('4/8');
      expect(find.text('Correct!'), findsOneWidget);
      await tapLabel('Next lesson');
      expect(find.text('What is tempo?'), findsOneWidget);
      expect(fake.volumes[fake.playingIds.single], 1);
      await tapLabel('Test Your Knowledge');
      await tapLabel('Two beats');
      expect(find.text('Correct!'), findsOneWidget);
      await tapLabel('Next lesson');
      expect(
        find.text('How do you measure distance on a map?'),
        findsOneWidget,
      );
      expect(fake.volumes[fake.playingIds.single], 1);
      await tapLabel('Test Your Knowledge');
      await tapLabel('8 km');
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Next lesson'), findsNothing);
      await tapLabel('View progress');
      expect(find.text('Lesson progress'), findsOneWidget);
      expect(find.textContaining('Continue with'), findsNothing);
      expect(fake.playingIds, isEmpty);
      await tapLabel('Retry missed questions (1)');
      expect(fake.playingIds, isEmpty);
      await tapLabel('Interest earned on previous interest');
      await tapLabel('See results');
      expect(find.text('1 of 1 correct'), findsOneWidget);
      await tapLabel('What does compound interest include?');
      expect(fake.playingIds, isEmpty);
      await tapLabel('Open lesson in feed');
      expect(find.text('What is compound interest?'), findsOneWidget);
      final activePlayer = tester
          .widgetList<ReelVideoPlayer>(find.byType(ReelVideoPlayer))
          .singleWhere((player) => player.isActive);
      expect(
        activePlayer.source.location,
        'assets/videos/compound_interest_en_001.mp4',
      );
      expect(fake.volumes[fake.playingIds.single], 1);
      expect(find.text('Answered 6/6 · Correct 6/6'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('Only the active reel video plays while swiping', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));

    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();

    final skyPlayer = fake.playingIds.single;
    expect(fake.volumes[skyPlayer], 0);
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pumpAndSettle();
    expect(fake.volumes[skyPlayer], 1);
    expect(fake.playingIds, {skyPlayer});

    fake.pauseFromSystem(skyPlayer);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(fake.playingIds, {skyPlayer});

    await tester.tap(find.byTooltip('Mute'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pumpAndSettle();
    expect(fake.volumes[skyPlayer], 1);
    expect(fake.playingIds, isEmpty);

    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(fake.playingIds, {skyPlayer});

    // İkinci karttaki API videosu oynar.
    await tester.drag(find.byType(PageView), const Offset(0, -700));
    await tester.pumpAndSettle();

    final activePlayers = tester
        .widgetList<ReelVideoPlayer>(find.byType(ReelVideoPlayer))
        .where((player) => player.isActive)
        .toList();

    expect(activePlayers, hasLength(1));
    expect(
      activePlayers.single.source.location,
      'assets/videos/api_intro_en_001.mp4',
    );
    expect(fake.playingIds, hasLength(1));
    expect(fake.playingIds, isNot(contains(skyPlayer)));

    final apiPlayer = fake.playingIds.single;
    expect(fake.volumes[apiPlayer], 1);
    await tester.drag(find.byType(PageView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text('What is compound interest?'), findsOneWidget);
    final financePlayer = fake.playingIds.single;
    expect(financePlayer, isNot(apiPlayer));
    expect(fake.volumes[financePlayer], 1);
    await tester.tap(find.byTooltip('Mute'));
    await tester.pumpAndSettle();
    expect(fake.volumes[financePlayer], 0);
    expect(fake.playingIds, {financePlayer});

    // API kartına dönünce yeniden oynar.
    await tester.drag(find.byType(PageView), const Offset(0, 700));
    await tester.pumpAndSettle();

    expect(fake.playingIds, hasLength(1));
    expect(fake.playingIds, isNot(contains(financePlayer)));
    expect(fake.volumes[fake.playingIds.single], 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Language changes keep narration on until the feed restarts', (
    tester,
  ) async {
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();
    final englishPlayer = fake.playingIds.single;
    await tester.tap(find.byTooltip('Unmute'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-menu')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, 'Türkçe'),
    );
    await tester.pumpAndSettle();

    final turkishPlayer = fake.playingIds.single;
    expect(turkishPlayer, isNot(englishPlayer));
    expect(fake.volumes[turkishPlayer], 1);
    expect(find.byTooltip('Sesi kapat'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const ReelMindApp());
    await tester.pumpAndSettle();
    expect(fake.volumes[fake.playingIds.single], 0);
    expect(find.byTooltip('Sesi aç'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Local asset video plays and is disposed', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ReelVideoPlayer(
            source: VideoSource.asset('assets/videos/api_intro_en_001.mp4'),
            isActive: true,
          ),
        ),
      ),
    );

    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }

    expect(fake.playingIds, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(fake.calls, contains('dispose'));
    expect(fake.playingIds, isEmpty);
  });
}
