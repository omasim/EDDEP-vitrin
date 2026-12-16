import 'dart:math' as math;
import 'dart:ui';

import '../../domain/world.dart';

/// Responsive placement of the islands and Lila's balloon.
///
/// Portrait screens stack the islands in a gentle zigzag; landscape screens
/// spread them in a row. Island rectangles never overlap, so each one is a
/// large, well separated touch target.
class MapLayout {
  const MapLayout._({
    required this.size,
    required this.islands,
    required this.balloonHome,
    required this.balloonHeight,
  });

  factory MapLayout.from(Size size) {
    final double w = size.width;
    final double h = size.height;
    final bool wide = w > h * 1.1;

    if (wide) {
      final double islandW = w * 0.29;
      final double islandH = math.min(islandW / 1.55, h * 0.4);
      return MapLayout._(
        size: size,
        islands: <World, Rect>{
          World.natureWorld: _rect(w * 0.17, h * 0.55, islandW, islandH),
          World.kindnessWorld: _rect(w * 0.5, h * 0.66, islandW, islandH),
          World.prayerGarden: _rect(w * 0.83, h * 0.55, islandW, islandH),
        },
        balloonHome: Offset(w * 0.335, h * 0.2),
        balloonHeight: h * 0.3,
      );
    }

    final double islandH = h * 0.22;
    final double islandW = math.min(w * 0.68, islandH * 1.55);
    return MapLayout._(
      size: size,
      islands: <World, Rect>{
        World.natureWorld: _rect(w * 0.36, h * 0.2, islandW, islandH),
        World.kindnessWorld: _rect(w * 0.64, h * 0.48, islandW, islandH),
        World.prayerGarden: _rect(w * 0.36, h * 0.76, islandW, islandH),
      },
      balloonHome: Offset(w * 0.17, h * 0.48),
      balloonHeight: math.min(h * 0.23, w * 0.55),
    );
  }

  static Rect _rect(double cx, double cy, double w, double h) =>
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);

  final Size size;
  final Map<World, Rect> islands;

  /// Centre of the balloon while it waits between the islands.
  final Offset balloonHome;
  final double balloonHeight;

  double get balloonWidth => balloonHeight * 0.66;

  /// Centre of the balloon when it hovers over [world]'s island.
  Offset dockFor(World world) {
    final Rect r = islands[world]!;
    return Offset(r.center.dx, r.top + r.height * 0.05 - balloonHeight * 0.3);
  }

  /// Point on the calm curved flight path from home to [world], t in 0..1.
  Offset flightPoint(World world, double t) {
    final Offset a = balloonHome;
    final Offset b = dockFor(world);
    final Offset mid = Offset.lerp(a, b, 0.5)!;
    final Offset control = mid + Offset(0, -size.height * 0.08);
    final double u = 1 - t;
    return a * (u * u) + control * (2 * u * t) + b * (t * t);
  }
}
