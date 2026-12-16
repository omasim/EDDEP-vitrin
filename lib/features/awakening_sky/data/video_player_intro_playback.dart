import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

import '../domain/services/intro_video_playback.dart';

/// [IntroVideoPlayback] backed by the `video_player` plugin (with
/// `video_player_win` on Windows). The clip is bundled as an asset.
class VideoPlayerIntroPlayback implements IntroVideoPlayback {
  /// [volume] is the sound level of the film (0..1), read when it is
  /// prepared. Silent by default; a film with Lila's voice passes the parents'
  /// speech volume.
  VideoPlayerIntroPlayback({
    this.asset = defaultAsset,
    double Function()? volume,
  }) : _volume = volume ?? (() => 0);

  static const String defaultAsset = 'assets/video/awakening_sky.mp4';

  final String asset;
  final double Function() _volume;
  VideoPlayerController? _controller;
  Completer<void>? _pending;
  bool _disposed = false;

  @override
  double get aspectRatio {
    final double? ratio = _controller?.value.aspectRatio;
    return ratio == null || ratio <= 0 ? 9 / 16 : ratio;
  }

  @override
  Future<bool> prepare() async {
    if (_disposed) return false;
    // A film that is not bundled is skipped at once, without asking the
    // platform player (which may take long to fail).
    if (!await _isBundled()) return false;
    if (_disposed) return false;
    try {
      final VideoPlayerController controller = VideoPlayerController.asset(
        asset,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _controller = controller;
      await controller.initialize().timeout(const Duration(seconds: 10));
      if (_disposed) return false;
      await controller.setVolume(_volume().clamp(0.0, 1.0));
      await controller.setLooping(false);
      return controller.value.isInitialized;
    } catch (_) {
      await _release();
      return false;
    }
  }

  Future<bool> _isBundled() async {
    try {
      final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
        rootBundle,
      );
      return manifest.listAssets().contains(asset);
    } catch (_) {
      // An unreadable manifest: let the player try.
      return true;
    }
  }

  @override
  Widget buildView() {
    final VideoPlayerController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return VideoPlayer(controller);
  }

  @override
  Future<void> playUntil(Duration until) => _play(null, until);

  @override
  Future<void> playSegment(Duration from, Duration to) => _play(from, to);

  @override
  Future<void> showFrame(Duration position) async {
    final VideoPlayerController? controller = _controller;
    if (controller == null || _disposed) return;
    _cancelPending();
    try {
      await controller.pause();
      await controller.seekTo(position);
    } catch (_) {
      // Best effort.
    }
  }

  Future<void> _play(Duration? from, Duration to) async {
    final VideoPlayerController? controller = _controller;
    if (controller == null || _disposed) return;
    _cancelPending();
    final Completer<void> done = _pending = Completer<void>();

    void onTick() {
      final VideoPlayerValue value = controller.value;
      if (value.hasError ||
          value.position >= to ||
          (value.isCompleted && !done.isCompleted)) {
        if (!done.isCompleted) done.complete();
      }
    }

    try {
      // Already resting on the start pose: go on from there, no seek needed.
      if (from != null &&
          (controller.value.position - from).abs() >
              const Duration(milliseconds: 300)) {
        await controller.seekTo(from);
      }
      controller.addListener(onTick);
      await controller.play();
      final Duration start = from ?? Duration.zero;
      await done.future.timeout(
        to - start + const Duration(seconds: 3),
        onTimeout: () {},
      );
    } catch (_) {
      // Fall through and pause.
    } finally {
      controller.removeListener(onTick);
    }
    // A newer request took over: it owns the playback state now.
    if (_disposed || !identical(_pending, done)) return;
    try {
      await controller.pause();
    } catch (_) {
      // Best effort.
    }
  }

  void _cancelPending() {
    final Completer<void>? pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) pending.complete();
  }

  Future<void> _release() async {
    final VideoPlayerController? controller = _controller;
    _controller = null;
    try {
      await controller?.dispose();
    } catch (_) {
      // Best effort.
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _cancelPending();
    await _release();
  }
}
