import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_reel.dart';

class SavedLessonStore {
  final _preferences = SharedPreferencesAsync();

  Future<Set<LessonId>> load() async {
    final values = await _preferences.getAll(
      allowList: {for (final id in LessonId.values) _key(id)},
    );
    return {
      for (final id in LessonId.values)
        if (values[_key(id)] == true) id,
    };
  }

  Future<void> setSaved(LessonId id, bool saved) => saved
      ? _preferences.setBool(_key(id), true)
      : _preferences.remove(_key(id));

  static String _key(LessonId id) => 'reelmind.savedLesson.${id.storageId}';
}
