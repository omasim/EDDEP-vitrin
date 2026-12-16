import 'dart:math' as math;
import 'dart:ui';

/// Responsive positions of the scene's actors, in viewport coordinates
/// (origin top-left of the screen once the camera has descended).
///
/// The full scene is two viewports tall: the sky occupies the first one, the
/// meadow the second. `y` values here are relative to the meadow viewport.
class SceneLayout {
  const SceneLayout._({
    required this.size,
    required this.lilaCenter,
    required this.lilaHeight,
    required this.flowerHeadCenter,
    required this.flowerHeadDiameter,
    required this.groundY,
  });

  factory SceneLayout.from(Size size) {
    final double w = size.width;
    final double h = size.height;
    final bool wide = w > h * 1.05;
    final double shortest = math.min(w, h);

    final double lilaHeight = wide ? h * 0.6 : math.min(h * 0.46, w * 1.3);
    final double flowerDiameter = wide ? h * 0.28 : math.min(w * 0.4, h * 0.2);

    final Offset lilaCenter = wide
        ? Offset(w * 0.34, h * 0.5)
        : Offset(w * 0.5, h * 0.37);
    final Offset flowerHead = wide
        ? Offset(w * 0.7, h * 0.56)
        : Offset(w * 0.5, h * 0.79 - shortest * 0.02);

    return SceneLayout._(
      size: size,
      lilaCenter: lilaCenter,
      lilaHeight: lilaHeight,
      flowerHeadCenter: flowerHead,
      flowerHeadDiameter: flowerDiameter,
      groundY: lilaCenter.dy + lilaHeight * 0.46,
    );
  }

  final Size size;
  final Offset lilaCenter;
  final double lilaHeight;
  final Offset flowerHeadCenter;
  final double flowerHeadDiameter;

  /// Meadow-viewport y of Lila's feet.
  final double groundY;
}
