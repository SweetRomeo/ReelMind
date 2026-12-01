import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/learning_reel.dart';
import '../models/video_source.dart';

List<LearningReel> buildReels(AppLocalizations l10n) {
  final language = l10n.localeName.startsWith('tr') ? 'tr' : 'en';
  return [
    LearningReel(
      id: LessonId.skyColor,
      category: l10n.science,
      title: l10n.skyTitle,
      description: l10n.skyDescription,
      icon: Icons.wb_sunny_outlined,
      color: const Color(0xFF1565C0),
      videoSource: VideoSource.asset(
        'assets/videos/sky_color_${language}_001.mp4',
      ),
    ),
    LearningReel(
      id: LessonId.apiIntro,
      category: l10n.technology,
      title: l10n.apiTitle,
      description: l10n.apiDescription,
      icon: Icons.code,
      color: const Color(0xFF673AB7),
      videoSource: VideoSource.asset(
        'assets/videos/api_intro_${language}_001.mp4',
      ),
    ),
    LearningReel(
      id: LessonId.compoundInterest,
      category: l10n.finance,
      title: l10n.interestTitle,
      description: l10n.interestDescription,
      icon: Icons.trending_up,
      color: const Color(0xFF00796B),
      videoSource: VideoSource.asset(
        'assets/videos/compound_interest_${language}_001.mp4',
      ),
    ),
    LearningReel(
      id: LessonId.equivalentFractions,
      category: l10n.math,
      title: l10n.fractionsTitle,
      description: l10n.fractionsDescription,
      icon: Icons.grid_on,
      color: const Color(0xFF7F4726),
      videoSource: VideoSource.asset(
        'assets/videos/equivalent_fractions_${language}_001.mp4',
      ),
    ),
    LearningReel(
      id: LessonId.musicalTempo,
      category: l10n.music,
      title: l10n.tempoTitle,
      description: l10n.tempoDescription,
      icon: Icons.music_note_outlined,
      color: const Color(0xFF674370),
      videoSource: VideoSource.asset(
        'assets/videos/musical_tempo_${language}_001.mp4',
      ),
    ),
    LearningReel(
      id: LessonId.mapScale,
      category: l10n.geography,
      title: l10n.scaleTitle,
      description: l10n.scaleDescription,
      icon: Icons.map_outlined,
      color: const Color(0xFF356454),
      videoSource: VideoSource.asset(
        'assets/videos/map_scale_${language}_001.mp4',
      ),
    ),
  ];
}
