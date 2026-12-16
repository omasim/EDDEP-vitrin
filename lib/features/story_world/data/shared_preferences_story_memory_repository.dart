import 'package:shared_preferences/shared_preferences.dart';

import '../domain/story_memory_repository.dart';
import '../domain/story_world.dart';

/// Stores memories in the platform's preference store.
class SharedPreferencesStoryMemoryRepository implements StoryMemoryRepository {
  SharedPreferencesStoryMemoryRepository(this._preferences);

  static const String _key = 'story_memories_v1';

  final SharedPreferences _preferences;

  @override
  Set<StoryId> load() {
    final List<String> names = _preferences.getStringList(_key) ?? <String>[];
    return <StoryId>{
      for (final StoryId id in StoryId.values)
        if (names.contains(id.name)) id,
    };
  }

  @override
  Future<void> save(Set<StoryId> memories) async {
    try {
      await _preferences.setStringList(_key, <String>[
        for (final StoryId id in memories) id.name,
      ]);
    } catch (_) {
      // A full or unavailable store must not break the story.
    }
  }
}

/// Keeps memories only for the current run. Used when no persistent store is
/// available.
class InMemoryStoryMemoryRepository implements StoryMemoryRepository {
  InMemoryStoryMemoryRepository([Set<StoryId> initial = const <StoryId>{}])
    : _memories = <StoryId>{...initial};

  Set<StoryId> _memories;

  @override
  Set<StoryId> load() => <StoryId>{..._memories};

  @override
  Future<void> save(Set<StoryId> memories) async {
    _memories = <StoryId>{...memories};
  }
}
