/// Timing of the map's visual and spoken beats.
class MapTimeline {
  const MapTimeline({
    required this.fadeIn,
    required this.questionDelay,
    required this.travel,
    required this.arrivalPause,
  });

  static const MapTimeline standard = MapTimeline(
    fadeIn: Duration(milliseconds: 1600),
    questionDelay: Duration(milliseconds: 1400),
    travel: Duration(milliseconds: 2600),
    arrivalPause: Duration(milliseconds: 300),
  );

  /// Reduced motion: no flight, only a very light fade before the next screen.
  static const MapTimeline reducedMotion = MapTimeline(
    fadeIn: Duration(milliseconds: 250),
    questionDelay: Duration(milliseconds: 600),
    travel: Duration.zero,
    arrivalPause: Duration(milliseconds: 250),
  );

  static MapTimeline of({required bool reduceMotion}) =>
      reduceMotion ? reducedMotion : standard;

  /// The map's gentle fade-in from a pale sky.
  final Duration fadeIn;

  /// Pause after the map appears before Lila asks her question.
  final Duration questionDelay;

  /// Lila's balloon flight to the chosen island.
  final Duration travel;

  /// Short rest after landing before the world opens.
  final Duration arrivalPause;
}
