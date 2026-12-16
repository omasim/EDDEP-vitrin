import 'story_completion.dart';

/// Keeps the list of finished stories (the illustrated history in the parent
/// area). Stored on the device only.
abstract interface class StoryHistoryRepository {
  List<StoryCompletion> load();

  Future<void> save(List<StoryCompletion> completions);
}
