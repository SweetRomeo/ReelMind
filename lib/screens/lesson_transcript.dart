import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/learning_reel.dart';

typedef _Scene = ({int start, String tr, String en});

class LessonTranscript extends StatefulWidget {
  const LessonTranscript({
    super.key,
    required this.lessonId,
    this.playbackPosition = const AlwaysStoppedAnimation<Duration?>(null),
  });

  final LessonId lessonId;
  final ValueListenable<Duration?> playbackPosition;

  @override
  State<LessonTranscript> createState() => _LessonTranscriptState();
}

class _LessonTranscriptState extends State<LessonTranscript> {
  late Future<List<_Scene>> _scenes = _loadScenes();
  final _currentSceneKey = GlobalKey();
  int? _visibleSceneStart;

  void _revealCurrentScene(int? start) {
    if (_visibleSceneStart == start) return;
    _visibleSceneStart = start;
    if (start == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _currentSceneKey.currentContext;
      if (row != null && _visibleSceneStart == start) {
        Scrollable.ensureVisible(row);
      }
    });
  }

  Future<List<_Scene>> _loadScenes() async {
    final key = widget.lessonId.narrationKey;
    final script = await DefaultAssetBundle.of(context)
        .loadStructuredData<Map<String, dynamic>>(
          'tools/reel_narration.json',
          (source) async => jsonDecode(source) as Map<String, dynamic>,
        );
    return [
      for (final scene in script[key] as List)
        (
          start: scene['start'] as int,
          tr: scene['tr'] as String,
          en: scene['en'] as String,
        ),
    ];
  }

  String _timestamp(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget _buildSceneList(
    BuildContext context,
    List<_Scene> scenes,
    Duration? position,
  ) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context)!;
    final current = scenes.lastIndexWhere(
      (scene) => position != null && scene.start <= position.inSeconds,
    );
    _revealCurrentScene(current < 0 ? null : scenes[current].start);
    return Column(
      children: [
        for (final (index, scene) in scenes.indexed)
          ListTile(
            key: index == current ? _currentSceneKey : null,
            selected: index == current,
            selectedTileColor: theme.colorScheme.secondaryContainer,
            selectedColor: theme.colorScheme.onSecondaryContainer,
            contentPadding: const EdgeInsets.only(right: 8),
            minLeadingWidth: 0,
            horizontalTitleGap: 12,
            titleAlignment: ListTileTitleAlignment.top,
            leading: Text(
              _timestamp(scene.start),
              semanticsLabel: position != null
                  ? l10n.playSceneAt(_timestamp(scene.start))
                  : null,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            title: Text(language == 'tr' ? scene.tr : scene.en),
            subtitle: index == current ? Text(l10n.currentScene) : null,
            trailing: position != null
                ? const Icon(Icons.play_arrow_rounded)
                : null,
            onTap: position != null
                ? () => Navigator.pop(context, Duration(seconds: scene.start))
                : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    container: true,
                    headingLevel: 2,
                    child: Text(
                      l10n.transcript,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
                const CloseButton(),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: FutureBuilder(
                  future: _scenes,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Column(
                        children: [
                          Text(l10n.transcriptLoadFailed),
                          TextButton(
                            onPressed: () =>
                                setState(() => _scenes = _loadScenes()),
                            child: Text(l10n.tryAgain),
                          ),
                        ],
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final scenes = snapshot.requireData;
                    return ValueListenableBuilder<Duration?>(
                      valueListenable: widget.playbackPosition,
                      builder: (context, position, _) =>
                          _buildSceneList(context, scenes, position),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
