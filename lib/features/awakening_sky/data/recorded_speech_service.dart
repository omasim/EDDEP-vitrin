import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../../../core/narration/voice_id.dart';
import '../domain/services/speech_service.dart';

/// [SpeechService] that plays a bundled voice recording of a sentence when
/// there is one, and lets the [fallback] (the device voice) speak otherwise.
///
/// Recordings are optional assets named `assets/audio/lila/<id>.mp3` (or
/// `.m4a`, `.ogg`, `.wav`), where `<id>` is [voiceIdOf] of the sentence (see
/// `docs/lila_voice.md`). Nothing is generated: a sentence without a recording
/// is simply spoken by the device voice, and one without any voice keeps its
/// natural pause. Recordings follow the parents' speech volume.
class RecordedSpeechService implements SpeechService {
  RecordedSpeechService(this._fallback, {double Function()? volume})
    : _volume = volume ?? (() => 1);

  static const String folder = 'assets/audio/lila/';
  static const List<String> _extensions = <String>[
    '.mp3',
    '.m4a',
    '.ogg',
    '.wav',
  ];
  static const Duration _longest = Duration(minutes: 1);

  final SpeechService _fallback;
  final double Function() _volume;

  Future<Set<String>>? _bundled;
  AudioPlayer? _player;
  Completer<void>? _playing;
  bool _disposed = false;

  Future<Set<String>> _loadBundled() => _bundled ??= () async {
    try {
      final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
        rootBundle,
      );
      return manifest
          .listAssets()
          .where((String path) => path.startsWith(folder))
          .toSet();
    } catch (_) {
      // Treat an unreadable manifest as "nothing bundled".
      return <String>{};
    }
  }();

  Future<String?> _find(String text) async {
    final Set<String> bundled = await _loadBundled();
    final String id = voiceIdOf(text);
    for (final String extension in _extensions) {
      final String path = '$folder$id$extension';
      if (bundled.contains(path)) return path;
    }
    return null;
  }

  @override
  Future<bool> speak(
    String text, {
    double pitch = SpeechService.defaultPitch,
  }) async {
    if (_disposed) return false;
    final String? path = await _find(text);
    if (path == null || _disposed) {
      return _fallback.speak(text, pitch: pitch);
    }

    final int epoch = _epoch;
    final Completer<void> done = _playing = Completer<void>();
    StreamSubscription<void>? subscription;
    bool played = false;
    try {
      final AudioPlayer player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(_volume().clamp(0.0, 1.0));
      subscription = player.onPlayerComplete.listen((_) {
        played = true;
        if (!done.isCompleted) done.complete();
      });
      await player.play(AssetSource(path.replaceFirst('assets/', '')));
      await done.future.timeout(_longest, onTimeout: () {});
    } catch (_) {
      played = false;
    } finally {
      await subscription?.cancel();
    }
    // A recording that could not be played must not leave the child in
    // silence: the device voice takes over (unless speech was stopped).
    if (!played && !_disposed && epoch == _epoch) {
      return _fallback.speak(text, pitch: pitch);
    }
    return played;
  }

  /// Changes whenever speech is stopped, so an interrupted recording is not
  /// repeated by the device voice.
  int _epoch = 0;

  @override
  Future<void> stop() async {
    _epoch++;
    final Completer<void>? playing = _playing;
    if (playing != null && !playing.isCompleted) playing.complete();
    try {
      await _player?.stop();
    } catch (_) {
      // Best effort.
    }
    await _fallback.stop();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stop();
    try {
      await _player?.dispose();
    } catch (_) {
      // Best effort.
    }
    _player = null;
    await _fallback.dispose();
  }
}
