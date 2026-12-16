import 'story_step.dart';
import 'story_world.dart';

/// A part of a story a child can start from. Its [entryMarks] are the
/// milestones that are already true when the story is entered here.
class StoryChapter {
  const StoryChapter(this.steps, {this.entryMarks = const <String>{}});

  final List<StoryStep> steps;
  final Set<String> entryMarks;
}

/// A complete story. Finishing it earns its memory on the map.
class Story {
  const Story({required this.id, required this.chapters});

  final StoryId id;
  final List<StoryChapter> chapters;

  StoryWorld get world => id.world;
}

/// One big picture door on a world's page.
class StoryPortal {
  const StoryPortal(this.story, this.label, {this.chapter = 0});

  final StoryId story;

  /// Screen-reader name of the door.
  final String label;

  /// Chapter the story starts from when this door is chosen.
  final int chapter;
}
