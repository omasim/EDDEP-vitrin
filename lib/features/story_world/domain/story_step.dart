import 'story_world.dart';

/// What the child chose so far, by question id.
typedef StoryChoices = Map<String, String>;

/// A place in a film picture the child can touch, in fractions of the picture:
/// the centre ([x] of its width, [y] of its height) and the [radius] as a
/// fraction of its width.
class FilmSpot {
  const FilmSpot(
    this.x,
    this.y,
    this.radius, {
    this.marked = true,
    this.pulled = false,
  });

  final double x;
  final double y;
  final double radius;

  /// Whether a ring shows the place. Without it the thing is simply touched.
  final bool marked;

  /// Whether the thing is taken hold of and pulled, not just touched.
  final bool pulled;
}

/// One thing the child can touch. Options are pictures: [icon] names the
/// illustration, [label] is only for screen readers. An option with a [spot]
/// has no button of its own: the child touches the thing in the film itself.
class StoryOption {
  const StoryOption(this.id, this.icon, this.label, {this.spot});

  final String id;
  final String icon;
  final String label;
  final FilmSpot? spot;
}

/// A single beat of a story. A story is a list of steps that the story player
/// runs one after another.
sealed class StoryStep {
  const StoryStep();
}

/// [speaker] says [text] aloud.
final class Say extends StoryStep {
  const Say(this.speaker, this.text);

  final Speaker speaker;
  final String text;
}

/// Silence; the picture keeps moving gently.
final class Pause extends StoryStep {
  const Pause(this.duration);

  final Duration duration;
}

/// Changes the picture to the scene named [scene].
final class SetScene extends StoryStep {
  const SetScene(this.scene);

  final String scene;
}

/// Records a milestone the pictures can react to.
final class Mark extends StoryStep {
  const Mark(this.milestone);

  final String milestone;
}

enum AskMode {
  /// The child picks one option. Every option leads to a good ending.
  choose,

  /// The child touches every option, one after another.
  sequence,
}

/// An invitation to touch.
///
/// Nothing here can be failed: a touch on the "wrong" picture only makes
/// Lila point to the right one, and if the child does not touch anything a
/// hint appears and then Lila carries on for them.
final class Ask extends StoryStep {
  const Ask({
    required this.id,
    required this.options,
    this.mode = AskMode.sequence,
    this.ordered = false,
    this.hints = const <String, String>{},
    this.reactions = const <String, List<StoryStep>>{},
    this.hintSpeaker = Speaker.lila,
    this.glowsFromStart = false,
    this.answer,
  });

  /// For [AskMode.choose]: the option that takes the story on. Touching another
  /// one only plays its reaction (something merry, never a "no") and the
  /// invitation stays open. If the child waits, Lila picks this one.
  final String? answer;

  final String id;
  final List<StoryOption> options;
  final AskMode mode;

  /// For [AskMode.sequence]: whether the options must be touched in the given
  /// order (otherwise any order is fine).
  final bool ordered;

  /// Spoken hint per option, said when the child is unsure or waits.
  final Map<String, String> hints;

  /// Steps that run right after an option was touched (or done for the child).
  final Map<String, List<StoryStep>> reactions;

  final Speaker hintSpeaker;

  /// Whether the first option glows right away (Lila gently shows where to
  /// touch), instead of only after a while.
  final bool glowsFromStart;
}

/// Steps that depend on earlier choices.
final class Branch extends StoryStep {
  const Branch(this.build);

  final List<StoryStep> Function(StoryChoices choices) build;
}

/// A song. The scene plays the recording `assets/audio/<recording>.*` when it
/// exists. Otherwise Lila recites the [lines] as a rhyme; nothing is faked.
///
/// [lineScenes] gives the picture that shows each line (a small movement per
/// verse); it may be shorter than [lines].
final class Song extends StoryStep {
  const Song(this.recording, this.lines, {this.lineScenes = const <String>[]});

  final String recording;
  final List<String> lines;
  final List<String> lineScenes;
}

/// A short animated film clip. When the clip is bundled it plays (muted:
/// voices, music and ambience are managed separately) and then rests on its
/// last frame, a safe pose where the child can choose; when it is not bundled,
/// the drawn picture of the current scene simply stays and the story goes on.
/// Nothing is faked.
///
/// [say] is spoken while the clip plays (both must end before the story goes
/// on).
final class PlayClip extends StoryStep {
  const PlayClip(this.name, {this.say});

  final String name;
  final Say? say;
}

/// A recording that must be heard undisturbed (the call to prayer). All other
/// sound and speech stops first. When the recording is not bundled yet, the
/// scene rests silently for [fallbackSilence].
final class Recording extends StoryStep {
  const Recording(this.recording, {required this.fallbackSilence});

  final String recording;
  final Duration fallbackSilence;
}
