import 'story_world.dart';

/// Keeps the memories a child earned so that they survive closing the app.
abstract interface class StoryMemoryRepository {
  /// The memories saved so far. Reads from an already loaded store, so the map
  /// can show them on its very first frame.
  Set<StoryId> load();

  /// Saves the complete set of memories.
  Future<void> save(Set<StoryId> memories);
}
