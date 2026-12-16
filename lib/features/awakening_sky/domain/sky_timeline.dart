/// Timing of the scene's visual beats.
class SkyTimeline {
  const SkyTimeline({
    required this.dawn,
    required this.descent,
    required this.flowerAppear,
    this.maxPause,
  });

  /// Full calm timeline.
  static const SkyTimeline standard = SkyTimeline(
    dawn: Duration(seconds: 6),
    descent: Duration(seconds: 7),
    flowerAppear: Duration(milliseconds: 1400),
  );

  /// Used when the system asks for reduced motion: the same order of events,
  /// but without long camera moves.
  static const SkyTimeline reducedMotion = SkyTimeline(
    dawn: Duration(seconds: 2),
    descent: Duration.zero,
    flowerAppear: Duration(milliseconds: 400),
  );

  /// Pacing of the filmed opening: light and camera move are baked into the
  /// video, so the narration starts when the video shows Lila waving (6.6 s)
  /// and her first words match her moving mouth and hand.
  static const SkyTimeline cinematic = SkyTimeline(
    dawn: Duration(milliseconds: 3000),
    descent: Duration(milliseconds: 3600),
    flowerAppear: Duration.zero,
    // The film holds Lila's last pose while she speaks: the silences
    // between her sentences are kept short so she is not left standing.
    maxPause: Duration(milliseconds: 700),
  );

  /// The filmed opening with reduced motion: the video is not played, the
  /// still pose is shown and the narration follows shortly.
  static const SkyTimeline cinematicReducedMotion = SkyTimeline(
    dawn: Duration(seconds: 1),
    descent: Duration.zero,
    flowerAppear: Duration.zero,
  );

  static SkyTimeline of({required bool reduceMotion}) =>
      reduceMotion ? reducedMotion : standard;

  /// Light fades in over [dawn]; the camera starts moving after this delay.
  final Duration dawn;

  /// Duration of the camera descent towards the meadow.
  final Duration descent;

  /// Duration of the flower's gentle grow-in.
  final Duration flowerAppear;

  /// Longest silence kept between Lila's sentences (null: as scripted).
  final Duration? maxPause;
}
