import '../../domain/story_step.dart';
import '../../domain/story_world.dart';

/// Which story to play and from which chapter. Equality lets Riverpod keep one
/// player per run.
class StoryRun {
  const StoryRun(this.story, {this.chapter = 0});

  final StoryId story;
  final int chapter;

  @override
  bool operator ==(Object other) =>
      other is StoryRun && other.story == story && other.chapter == chapter;

  @override
  int get hashCode => Object.hash(story, chapter);
}

/// The touch invitation currently offered to the child.
class StoryDock {
  const StoryDock({
    required this.id,
    required this.options,
    required this.mode,
    this.used = const <String>{},
    this.hintOption,
    this.enabled = true,
  });

  final String id;
  final List<StoryOption> options;
  final AskMode mode;

  /// Options already touched in a sequence.
  final Set<String> used;

  /// Option that glows to show the child where to touch.
  final String? hintOption;

  /// False while the story reacts to a touch, so touches cannot pile up.
  final bool enabled;

  StoryDock copyWith({
    Set<String>? used,
    String? hintOption,
    bool clearHint = false,
    bool? enabled,
  }) {
    return StoryDock(
      id: id,
      options: options,
      mode: mode,
      used: used ?? this.used,
      hintOption: clearHint ? null : hintOption ?? this.hintOption,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Everything the story pictures need to draw the current moment.
class StoryPlayerState {
  const StoryPlayerState({
    this.speaker,
    this.isSpeaking = false,
    this.scene = '',
    this.done = const <String>{},
    this.choices = const <String, String>{},
    this.dock,
    this.singing = false,
    this.silent = false,
    this.finished = false,
    this.filmShown = false,
  });

  /// Who spoke last (their portrait stays visible).
  final Speaker? speaker;
  final bool isSpeaking;

  /// Name of the current picture (see [StoryScripts]).
  final String scene;

  /// Milestones reached so far.
  final Set<String> done;

  /// The child's choices by question id.
  final StoryChoices choices;
  final StoryDock? dock;

  /// A song is playing (or being recited).
  final bool singing;

  /// A recording plays undisturbed: no speech, no other sound, no touch task.
  final bool silent;
  final bool finished;

  /// A film clip has played and rests on screen: the film already shows what
  /// the drawn pictures would otherwise show.
  final bool filmShown;

  StoryPlayerState copyWith({
    Speaker? speaker,
    bool? isSpeaking,
    String? scene,
    Set<String>? done,
    StoryChoices? choices,
    StoryDock? dock,
    bool clearDock = false,
    bool? singing,
    bool? silent,
    bool? finished,
    bool? filmShown,
  }) {
    return StoryPlayerState(
      speaker: speaker ?? this.speaker,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      scene: scene ?? this.scene,
      done: done ?? this.done,
      choices: choices ?? this.choices,
      dock: clearDock ? null : dock ?? this.dock,
      singing: singing ?? this.singing,
      silent: silent ?? this.silent,
      finished: finished ?? this.finished,
      filmShown: filmShown ?? this.filmShown,
    );
  }
}
