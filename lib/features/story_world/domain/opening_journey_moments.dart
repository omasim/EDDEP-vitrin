/// Key moments of the opening journey film
/// (`assets/videos/opening/opening_journey.mp4`, 20 s, silent).
///
/// The film was made from the approved flower-touch picture. Between
/// [forestEnd] and [islandsStart] it shows a game menu with buttons, and after
/// [islandsHold] it shows its own world bubbles: neither is ever played, the
/// app offers its own worlds instead.
abstract final class OpeningJourneyMoments {
  /// A finger touches the flower; Lila jumps for joy, claps, dances through
  /// the forest and runs off down the path. Ends on the first swirl of light.
  static const Duration forestEnd = Duration(milliseconds: 8800);

  /// Lila claps from about here: the applause sound starts.
  static const Duration applauseAt = Duration(milliseconds: 1600);

  /// The forest begins: the song starts (when its recording is bundled).
  static const Duration songAt = Duration(milliseconds: 2300);

  /// Lila arrives on the stone path under the floating islands.
  static const Duration islandsStart = Duration(milliseconds: 13000);

  /// Lila greets the child; the film rests on this frame while the worlds are
  /// offered.
  static const Duration islandsHold = Duration(milliseconds: 17400);

  /// Length of the light that carries the forest into the islands.
  static const Duration veil = Duration(milliseconds: 450);

  /// The recording of the opening song: `assets/audio/opening_song.*`.
  static const String songRecording = 'opening_song';
}
