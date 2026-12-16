/// Speaks Lila's lines aloud.
abstract interface class SpeechService {
  /// Speaks [text] and completes when speech has ended.
  ///
  /// Returns `false` when nothing could be spoken (for example when the
  /// device has no Turkish voice); callers then keep their own pacing.
  /// Never throws.
  ///
  /// [pitch] (about 0.8 – 1.5) lets different characters sound different.
  Future<bool> speak(String text, {double pitch = defaultPitch});

  /// Lila's own voice pitch.
  static const double defaultPitch = 1.1;

  /// Interrupts current speech.
  Future<void> stop();

  /// Releases native resources. Safe to call more than once.
  Future<void> dispose();
}
