import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/story_completion.dart';
import '../domain/story_history_repository.dart';

/// Stores the story history in the platform's preference store.
class PreferencesStoryHistoryRepository implements StoryHistoryRepository {
  PreferencesStoryHistoryRepository(this._preferences);

  static const String _key = 'story_history_v1';

  final SharedPreferences _preferences;

  @override
  List<StoryCompletion> load() {
    final String? raw = _preferences.getString(_key);
    if (raw == null) return <StoryCompletion>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        return <StoryCompletion>[
          for (final Object? item in decoded)
            if (StoryCompletion.fromJson(item) case final StoryCompletion c) c,
        ];
      }
    } catch (_) {
      // Damaged data starts an empty history.
    }
    return <StoryCompletion>[];
  }

  @override
  Future<void> save(List<StoryCompletion> completions) async {
    try {
      await _preferences.setString(
        _key,
        jsonEncode(<Object?>[
          for (final StoryCompletion c in completions) c.toJson(),
        ]),
      );
    } catch (_) {
      // A full or unavailable store must not break the story.
    }
  }
}

/// Keeps the history for the current run only.
class InMemoryStoryHistoryRepository implements StoryHistoryRepository {
  InMemoryStoryHistoryRepository([
    List<StoryCompletion> initial = const <StoryCompletion>[],
  ]) : _items = <StoryCompletion>[...initial];

  List<StoryCompletion> _items;

  @override
  List<StoryCompletion> load() => <StoryCompletion>[..._items];

  @override
  Future<void> save(List<StoryCompletion> completions) async {
    _items = <StoryCompletion>[...completions];
  }
}
