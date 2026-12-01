import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelmind/data/reel_data.dart';
import 'package:reelmind/l10n/app_localizations.dart';
import 'package:reelmind/models/learning_reel.dart';
import 'package:reelmind/models/video_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Every lesson has a localized video and matching transcript', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets().toSet();
    final narration = jsonDecode(
      await rootBundle.loadString('tools/reel_narration.json'),
    ) as Map<String, dynamic>;
    for (final locale in AppLocalizations.supportedLocales) {
      final reels = buildReels(await AppLocalizations.delegate.load(locale));
      expect(reels.map((reel) => reel.id), unorderedEquals(LessonId.values));
      for (final reel in reels) {
        expect(reel.videoSource?.type, VideoSourceType.asset);
        final path = reel.videoSource!.location;
        expect(path, endsWith('_${locale.languageCode}_001.mp4'));
        expect(assets, contains(path));
        final scenes = narration[reel.id.narrationKey] as List;
        expect(scenes.first['start'], 0);
        for (final scene in scenes) {
          expect(
            scene[locale.languageCode],
            isA<String>().having(
              (line) => line.trim(),
              'transcript line',
              isNotEmpty,
            ),
          );
        }
      }
    }
  });

  test(
    'Reel content and narrated videos follow the selected language',
    () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final tr = await AppLocalizations.delegate.load(const Locale('tr'));

      final englishReels = buildReels(en);
      final turkishReels = buildReels(tr);

      expect(englishReels[0].title, en.skyTitle);
      expect(turkishReels[0].title, tr.skyTitle);
      expect(
        englishReels[0].videoSource?.location,
        'assets/videos/sky_color_en_001.mp4',
      );
      expect(
        turkishReels[0].videoSource?.location,
        'assets/videos/sky_color_tr_001.mp4',
      );

      expect(englishReels[1].title, en.apiTitle);
      expect(turkishReels[1].title, tr.apiTitle);
      expect(englishReels[1].description, en.apiDescription);
      expect(turkishReels[1].description, tr.apiDescription);

      expect(
        englishReels[1].videoSource?.location,
        'assets/videos/api_intro_en_001.mp4',
      );
      expect(
        turkishReels[1].videoSource?.location,
        'assets/videos/api_intro_tr_001.mp4',
      );
      expect(englishReels[2].title, en.interestTitle);
      expect(turkishReels[2].title, tr.interestTitle);
      expect(
        englishReels[2].videoSource?.location,
        'assets/videos/compound_interest_en_001.mp4',
      );
      expect(
        turkishReels[2].videoSource?.location,
        'assets/videos/compound_interest_tr_001.mp4',
      );
      expect(englishReels[3].category, en.math);
      expect(turkishReels[3].title, tr.fractionsTitle);
      expect(englishReels[4].category, en.music);
      expect(turkishReels[4].title, tr.tempoTitle);
      expect(englishReels[5].category, en.geography);
      expect(turkishReels[5].title, tr.scaleTitle);
    },
  );
}
