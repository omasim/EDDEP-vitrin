import 'package:flutter/widgets.dart';

/// Plays the filmed opening ("Uyanan Gökyüzü") and lets the scene pause it on
/// chosen frames.
///
/// The interface exposes the picture as a widget ([buildView]) so that the
/// scene does not depend on a particular video plugin. Every method is
/// best-effort and never throws.
abstract interface class IntroVideoPlayback {
  /// Prepares playback. Returns `false` when the video cannot be played on
  /// this device; the caller should then use its drawn fallback.
  Future<bool> prepare();

  /// Native size ratio (width / height) of the picture; valid after
  /// [prepare] succeeded.
  double get aspectRatio;

  /// The picture. Silent: the scene supplies all sound itself.
  Widget buildView();

  /// Plays from the beginning and pauses on the frame at [until].
  /// Completes once paused (or if playback fails).
  Future<void> playUntil(Duration until);

  /// Jumps to [position] and pauses there.
  Future<void> showFrame(Duration position);

  /// Plays the clip between [from] and [to], pausing on the last frame.
  /// Completes once paused (or if playback fails).
  Future<void> playSegment(Duration from, Duration to);

  /// Stops playback and releases the video. Safe to call more than once.
  Future<void> dispose();
}
