import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Lila's bundled illustration layers and the coordinates that tie them
/// together. All coordinates are pixels of `lila_body.png` (510 × 885).
///
/// Produced by `tool/extract_lila.ps1`; when the artwork is replaced by native
/// high-resolution renders, keep this canvas layout (or update these values).
class LilaArtwork extends ChangeNotifier {
  LilaArtwork() {
    _load(_bodyAsset, (ui.Image image) => body = image);
    _load(_mouthAsset, (ui.Image image) => mouthOpen = image);
  }

  static const String _bodyAsset = 'assets/lila/lila_body.png';
  static const String _mouthAsset = 'assets/lila/lila_mouth_open.png';

  static const double width = 510;
  static const double height = 885;
  static const double aspectRatio = width / height;

  /// Top-left of the open-mouth overlay on the body canvas.
  static const Offset mouthOrigin = Offset(196, 300);

  /// Shoulder joint of the waving arm; the arm bends around this point.
  static const Offset shoulderPivot = Offset(176, 430);

  /// Horizontal extent of the waving arm's sleeve blending into the torso.
  static const double armFullUntilX = 140;
  static const double armNoneFromX = 180;

  /// Vertical band of the waving arm.
  static const double armTopFadeFrom = 390;
  static const double armTopFadeTo = 440;
  static const double armBottomFadeFrom = 540;
  static const double armBottomFadeTo = 580;

  /// Where the soles rest, used to place the ground shadow.
  static const Offset feetCentre = Offset(257, 848);
  static const double feetWidth = 290;

  ui.Image? body;
  ui.Image? mouthOpen;

  bool get isReady => body != null && mouthOpen != null;

  final List<_Subscription> _subscriptions = <_Subscription>[];
  bool _disposed = false;

  void _load(String asset, void Function(ui.Image) assign) {
    final ImageStream stream = AssetImage(
      asset,
    ).resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (ImageInfo info, bool _) {
        final ImageInfo held = info.clone();
        if (_disposed) {
          held.dispose();
          return;
        }
        assign(held.image);
        _subscriptions.add(_Subscription(stream, listener, held));
        notifyListeners();
      },
      onError: (Object error, StackTrace? stack) {
        // A missing asset leaves the scene without Lila rather than crashing.
      },
    );
    stream.addListener(listener);
  }

  @override
  void dispose() {
    _disposed = true;
    for (final _Subscription s in _subscriptions) {
      s.stream.removeListener(s.listener);
      s.info.dispose();
    }
    _subscriptions.clear();
    body = null;
    mouthOpen = null;
    super.dispose();
  }
}

class _Subscription {
  const _Subscription(this.stream, this.listener, this.info);

  final ImageStream stream;
  final ImageStreamListener listener;
  final ImageInfo info;
}
