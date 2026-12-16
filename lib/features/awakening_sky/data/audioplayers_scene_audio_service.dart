import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../domain/services/scene_audio_service.dart';

/// [SceneAudioService] that plays the bundled, procedurally generated
/// ambience and chime (see `tool/generate_audio.dart`).
///
/// [ambienceVolume] is the parents' ambient-sound setting (0..1). It scales
/// every level here and can change while sound is playing ([refreshVolume]).
class AudioplayersSceneAudioService implements SceneAudioService {
  AudioplayersSceneAudioService({double Function()? ambienceVolume})
    : _setting = ambienceVolume ?? (() => 1);

  static const String _ambienceAsset = 'audio/morning_ambience.wav';
  static const String _chimeAsset = 'audio/flower_chime.wav';
  static const String _applauseAsset = 'audio/applause.wav';
  static const double _ambienceLevel = 0.45;
  static const double _duckedLevel = 0.15;
  static const double _chimeLevel = 0.7;
  static const double _applauseLevel = 0.6;
  static const Duration _fadeDuration = Duration(seconds: 4);
  static const Duration _fadeStep = Duration(milliseconds: 100);

  final double Function() _setting;

  AudioPlayer? _ambience;
  AudioPlayer? _chime;
  AudioPlayer? _applause;
  Timer? _fadeTimer;
  bool _ducked = false;
  bool _disposed = false;

  double get _scale => _setting().clamp(0.0, 1.0);

  double get _restingLevel =>
      (_ducked ? _duckedLevel : _ambienceLevel) * _scale;

  @override
  Future<void> startAmbience() async {
    if (_disposed) return;
    try {
      final AudioPlayer player = _ambience ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(0);
      if (_disposed) return;
      await player.play(AssetSource(_ambienceAsset));
      if (_disposed) {
        await player.stop();
        return;
      }
      _fadeIn(player);
    } catch (_) {
      // Missing audio output must never break the scene.
    }
  }

  void _fadeIn(AudioPlayer player) {
    _fadeTimer?.cancel();
    final int steps = _fadeDuration.inMilliseconds ~/ _fadeStep.inMilliseconds;
    int step = 0;
    _fadeTimer = Timer.periodic(_fadeStep, (Timer timer) {
      step++;
      unawaited(
        player
            .setVolume(_restingLevel * (step / steps))
            .catchError((Object _) {}),
      );
      if (step >= steps) timer.cancel();
    });
  }

  /// Applies the parents' volume setting to sound that is already playing.
  Future<void> refreshVolume() async {
    if (_disposed || (_fadeTimer?.isActive ?? false)) return;
    try {
      await _ambience?.setVolume(_restingLevel);
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> duck({required bool ducked}) async {
    if (_disposed) return;
    _ducked = ducked;
    final AudioPlayer? player = _ambience;
    if (player == null) return;
    _fadeTimer?.cancel();
    try {
      await player.setVolume(_restingLevel);
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> playChime() async {
    if (_disposed) return;
    try {
      final AudioPlayer player = _chime ??= AudioPlayer();
      await player.stop();
      await player.setVolume(_chimeLevel * _scale);
      await player.play(AssetSource(_chimeAsset));
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> playApplause() async {
    if (_disposed) return;
    try {
      final AudioPlayer player = _applause ??= AudioPlayer();
      await player.stop();
      await player.setVolume(_applauseLevel * _scale);
      await player.play(AssetSource(_applauseAsset));
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> stop() async {
    _fadeTimer?.cancel();
    _ducked = false;
    try {
      await _ambience?.stop();
      await _chime?.stop();
      await _applause?.stop();
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _fadeTimer?.cancel();
    final AudioPlayer? ambience = _ambience;
    final AudioPlayer? chime = _chime;
    final AudioPlayer? applause = _applause;
    _ambience = null;
    _chime = null;
    _applause = null;
    try {
      await ambience?.dispose();
      await chime?.dispose();
      await applause?.dispose();
    } catch (_) {
      // Best effort.
    }
  }
}
