import 'dart:math' as math;
import 'package:flutter/rendering.dart';

/// Colours of an island's grassy top and its soil.
class IslandPalette {
  const IslandPalette({
    required this.surface,
    required this.surfaceLight,
    required this.soil,
  });

  final Color surface;
  final Color surfaceLight;
  final Color soil;
}

/// Centre of an island's grassy surface inside its rectangle [r].
Offset islandGround(Rect r) => Offset(r.center.dx, r.top + r.height * 0.6);

// (x fraction, y fraction, radius as a fraction of the island height)
const List<(double, double, double)> _puffs = <(double, double, double)>[
  (0.12, 0.86, 0.13),
  (0.28, 0.9, 0.16),
  (0.48, 0.92, 0.18),
  (0.68, 0.9, 0.16),
  (0.86, 0.86, 0.13),
  (0.38, 0.82, 0.11),
  (0.6, 0.83, 0.12),
];

/// Paints the floating island: soil body, grassy surface and the soft cloud it
/// rests on. Decoration is painted by the caller afterwards.
void paintIslandBase(
  Canvas canvas,
  Rect r,
  IslandPalette palette, {
  required double cycle,
  required bool moving,
}) {
  final double w = r.width;
  final double h = r.height;
  final Rect surface = Rect.fromCenter(
    center: Offset(r.center.dx, r.top + h * 0.6),
    width: w * 0.86,
    height: h * 0.3,
  );

  final Path body = Path()
    ..moveTo(surface.left, surface.center.dy)
    ..cubicTo(
      surface.left + w * 0.02,
      r.top + h * 0.92,
      surface.right - w * 0.02,
      r.top + h * 0.92,
      surface.right,
      surface.center.dy,
    )
    ..close();
  canvas.drawPath(body, Paint()..color = palette.soil);

  canvas.drawOval(surface, Paint()..color = palette.surface);
  canvas.drawOval(
    Rect.fromCenter(
      center: surface.center + Offset(-w * 0.04, -h * 0.02),
      width: surface.width * 0.8,
      height: surface.height * 0.7,
    ),
    Paint()..color = palette.surfaceLight.withValues(alpha: 0.7),
  );

  final Paint cloud = Paint()
    ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.96)
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * 0.012);
  for (int i = 0; i < _puffs.length; i++) {
    final (double x, double y, double radius) = _puffs[i];
    final double drift = moving
        ? math.sin(2 * math.pi * (cycle * 2 + i * 0.17)) * w * 0.008
        : 0;
    canvas.drawCircle(
      Offset(r.left + w * x + drift, r.top + h * y),
      h * radius,
      cloud,
    );
  }
}
