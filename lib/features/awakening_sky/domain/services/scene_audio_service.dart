/// Ambient sound bed and short effects of the scene.
///
/// All methods are best-effort and never throw: a device without audio output
/// must not break the scene.
abstract interface class SceneAudioService {
  /// Starts the looping morning ambience (birds and light wind), fading in.
  Future<void> startAmbience();

  /// Lowers the ambience while Lila speaks ([ducked] true) and restores it
  /// afterwards.
  Future<void> duck({required bool ducked});

  /// Plays the gentle chime that answers a touch on the flower.
  Future<void> playChime();

  /// Plays the applause that answers Lila's joy.
  Future<void> playApplause();

  /// Stops all sound.
  Future<void> stop();

  /// Releases native resources. Safe to call more than once.
  Future<void> dispose();
}
