import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../domain/services/story_audio_service.dart';

/// [StoryAudioService] backed by `audioplayers` and the app's asset bundle.
///
/// Songs follow the parents' song volume ([songVolume], 0..1). The call to
/// prayer always plays at full level: only the device volume changes it, so
/// an app setting can never silence it by accident.
class AudioplayersStoryAudioService implements StoryAudioService {
  AudioplayersStoryAudioService({double Function()? songVolume})
    : _songSetting = songVolume ?? (() => 1);

  static const List<String> _extensions = <String>[
    '.mp3',
    '.m4a',
    '.ogg',
    '.wav',
  ];
  static const String _callToPrayer = 'ezan';

  final double Function() _songSetting;

  AudioPlayer? _player;
  Completer<void>? _playing;
  String? _playingName;
  bool _disposed = false;

  double _levelFor(String name) =>
      name == _callToPrayer ? 1 : _songSetting().clamp(0.0, 1.0);

  Future<String?> _find(String name) async {
    try {
      final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
        rootBundle,
      );
      for (final String extension in _extensions) {
        final String path = 'assets/audio/$name$extension';
        if (manifest.listAssets().contains(path)) return path;
      }
    } catch (_) {
      // Treat an unreadable manifest as "not bundled".
    }
    return null;
  }

  @override
  Future<bool> isAvailable(String name) async => await _find(name) != null;

  @override
  Future<bool> playToEnd(
    String name, {
    Duration maxDuration = const Duration(minutes: 5),
  }) async {
    if (_disposed) return false;
    final String? path = await _find(name);
    if (path == null || _disposed) return false;

    final Completer<void> done = _playing = Completer<void>();
    _playingName = name;
    bool finished = false;
    StreamSubscription<void>? subscription;
    try {
      final AudioPlayer player = _player ??= AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(_levelFor(name));
      subscription = player.onPlayerComplete.listen((_) {
        finished = true;
        if (!done.isCompleted) done.complete();
      });
      await player.play(AssetSource(path.replaceFirst('assets/', '')));
      await done.future.timeout(maxDuration, onTimeout: () {});
    } catch (_) {
      finished = false;
    } finally {
      await subscription?.cancel();
      _playingName = null;
    }
    return finished;
  }

  /// Applies the parents' song volume to a song that is playing right now.
  Future<void> refreshVolume() async {
    final String? name = _playingName;
    if (_disposed || name == null) return;
    try {
      await _player?.setVolume(_levelFor(name));
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> stop() async {
    final Completer<void>? playing = _playing;
    if (playing != null && !playing.isCompleted) playing.complete();
    try {
      await _player?.stop();
    } catch (_) {
      // Best effort.
    }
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
  }
}
