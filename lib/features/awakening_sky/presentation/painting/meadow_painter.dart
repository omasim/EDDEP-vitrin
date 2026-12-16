import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import 'flower_drawing.dart';

/// Paints the static hills and scattered small flowers in the lower half of
/// the two-viewport-tall scene. It never changes, so it is painted once.
class MeadowPainter extends CustomPainter {
  const MeadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height / 2;

    _hill(canvas, w, h * 1.03, h * 0.05, const Color(0xFFCFD9F0), 1.0, size);
    _hill(canvas, w, h * 1.12, h * 0.06, const Color(0xFFB9DDC0), 1.7, size);

    final Rect meadow = Rect.fromLTWH(0, h * 1.25, w, h * 0.75);
    canvas.drawRect(
      meadow,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFA9DBA5), Color(0xFF8CCB8E)],
        ).createShader(meadow),
    );
    // Soft hill over the meadow edge.
    _hill(canvas, w, h * 1.2, h * 0.04, const Color(0xFFA9DBA5), 0.8, size);

    final math.Random random = math.Random(11);
    final double unit = math.min(w, h);
    for (int i = 0; i < 38; i++) {
      final double t = random.nextDouble();
      final double y = h * 1.28 + t * h * 0.72;
      final double height = unit * (0.03 + 0.075 * t);
      drawSmallFlower(
        canvas,
        base: Offset(random.nextDouble() * w, y),
        height: height,
        petal: meadowPetalColors[random.nextInt(meadowPetalColors.length)],
      );
    }
  }

  void _hill(
    Canvas canvas,
    double w,
    double baseY,
    double amplitude,
    Color color,
    double waves,
    Size size,
  ) {
    final Path path = Path()..moveTo(0, size.height);
    path.lineTo(0, baseY);
    for (double x = 0; x <= w; x += 4) {
      path.lineTo(x, baseY + math.sin(x / w * math.pi * 2 * waves) * amplitude);
    }
    path
      ..lineTo(w, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(MeadowPainter old) => false;
}
