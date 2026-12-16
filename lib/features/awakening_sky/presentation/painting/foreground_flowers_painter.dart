import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import 'flower_drawing.dart';

/// Tall flowers in front of Lila's feet so she appears between them.
/// [cycle] (0..1, looping) makes them lean gently in the breeze.
class ForegroundFlowersPainter extends CustomPainter {
  const ForegroundFlowersPainter({
    required this.groundY,
    required this.cycle,
    required this.lilaHeight,
  });

  /// y (in painter coordinates) of Lila's feet.
  final double groundY;
  final double cycle;
  final double lilaHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(5);
    const int count = 16;
    for (int i = 0; i < count; i++) {
      final double x = (i + random.nextDouble() * 0.8) / count * size.width;
      final double y =
          groundY + lilaHeight * (0.04 + 0.08 * random.nextDouble());
      final double height = lilaHeight * (0.06 + 0.09 * random.nextDouble());
      final double phase = random.nextDouble();
      drawSmallFlower(
        canvas,
        base: Offset(x, y),
        height: height,
        petal: meadowPetalColors[random.nextInt(meadowPetalColors.length)],
        sway: math.sin(2 * math.pi * (cycle * 6 + phase)) * 0.35,
      );
    }
  }

  @override
  bool shouldRepaint(ForegroundFlowersPainter old) =>
      old.cycle != cycle ||
      old.groundY != groundY ||
      old.lilaHeight != lilaHeight;
}
