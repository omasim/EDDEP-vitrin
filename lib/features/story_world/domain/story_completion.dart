import 'story_world.dart';

/// One time a child finished a story.
class StoryCompletion {
  const StoryCompletion(this.story, this.completedAt);

  final StoryId story;
  final DateTime completedAt;

  Map<String, Object?> toJson() => <String, Object?>{
    's': story.name,
    't': completedAt.toIso8601String(),
  };

  /// Returns null for entries that cannot be read any more (for example a
  /// story that no longer exists).
  static StoryCompletion? fromJson(Object? json) {
    if (json is! Map) return null;
    final Object? name = json['s'];
    final Object? time = json['t'];
    if (name is! String || time is! String) return null;
    final DateTime? at = DateTime.tryParse(time);
    if (at == null) return null;
    for (final StoryId id in StoryId.values) {
      if (id.name == name) return StoryCompletion(id, at);
    }
    return null;
  }
}
