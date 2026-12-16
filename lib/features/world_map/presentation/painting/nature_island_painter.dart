import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import '../../../awakening_sky/presentation/painting/big_flower_painter.dart';
import '../../../awakening_sky/presentation/painting/flower_drawing.dart';
import 'island_base.dart';
import 'nature_motifs.dart';

/// Allah'ın Güzel Dünyası: a big flower, a few butterflies and birds.
///
/// Paints into a canvas the size of the island; motion uses whole multiples of
/// [cycle] so the loop is seamless.
class NatureIslandPainter extends CustomPainter {
  const NatureIslandPainter({required this.cycle, required this.moving});

  final double cycle;
  final bool moving;

  static const IslandPalette palette = IslandPalette(
    surface: Color(0xFFA9DBA5),
    surfaceLight: Color(0xFFC7EDBF),
    soil: Color(0xFFE3C8A6),
  );

  static const List<(Color, Color)> _butterflyColors = <(Color, Color)>[
    (Color(0xFFFFB2C6), Color(0xFFFFD6E0)),
    (Color(0xFFCDB8F5), Color(0xFFE6DAF7)),
    (Color(0xFFFFD98A), Color(0xFFFFEBB8)),
  ];

  // Butterflies stay to the sides so the big flower remains clearly visible.
  static const List<(double, double)> _butterflyAnchors = <(double, double)>[
    (0.2, 0.3),
    (0.8, 0.3),
    (0.7, 0.1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double w = size.width;
    final double h = size.height;
    paintIslandBase(canvas, r, palette, cycle: cycle, moving: moving);

    _paintSmallFlowers(canvas, w, h);

    final double head = h * 0.34;
    final double stem = h * 0.6;
    canvas.save();
    canvas.translate(w / 2 - head * 0.95, h * 0.63 - stem);
    BigFlowerPainter(
      headDiameter: head,
      sway: moving ? math.sin(2 * math.pi * cycle * 3) * 0.1 : 0,
      bloom: 0,
    ).paint(canvas, Size(head * 1.9, stem));
    canvas.restore();

    for (int i = 0; i < 3; i++) {
      final double phase = i / 3;
      final double a = moving ? 2 * math.pi * (cycle * 2 + phase) : phase * 6;
      final double b = moving
          ? 2 * math.pi * (cycle * 3 + phase * 2)
          : phase * 9;
      final Offset centre = Offset(
        w * _butterflyAnchors[i].$1,
        h * _butterflyAnchors[i].$2,
      );
      final double flap = moving
          ? 0.4 + 0.6 * math.sin(2 * math.pi * cycle * 36 + i).abs()
          : 0.8;
      drawButterfly(
        canvas,
        centre + Offset(math.sin(a) * w * 0.07, math.sin(b) * h * 0.05),
        h * 0.13,
        flap: flap,
        wing: _butterflyColors[i].$1,
        wingAccent: _butterflyColors[i].$2,
        angle: math.cos(a) * 0.3,
      );
    }

    for (int i = 0; i < 2; i++) {
      final double t = moving ? (cycle * 2 + i * 0.5) % 1 : 0.2 + i * 0.5;
      final double x = -w * 0.1 + t * w * 1.2;
      final double y =
          h * (0.1 + 0.07 * i) + math.sin(t * 2 * math.pi) * h * 0.03;
      final double flap = moving
          ? math.sin(2 * math.pi * cycle * 30 + i * 2)
          : 0;
      drawGlidingBird(
        canvas,
        Offset(x, y),
        h * 0.07,
        flap: flap,
        color: const Color(0xFF8593BD),
      );
    }
  }

  void _paintSmallFlowers(Canvas canvas, double w, double h) {
    final math.Random random = math.Random(21);
    for (int i = 0; i < 9; i++) {
      final double angle = random.nextDouble() * 2 * math.pi;
      final double radius = 0.4 + 0.6 * random.nextDouble();
      final Offset base = Offset(
        w / 2 + math.cos(angle) * radius * w * 0.36,
        h * 0.6 + math.sin(angle) * radius * h * 0.1,
      );
      if ((base.dx - w / 2).abs() < w * 0.07) continue;
      drawSmallFlower(
        canvas,
        base: base,
        height: h * (0.08 + 0.05 * random.nextDouble()),
        petal: meadowPetalColors[random.nextInt(meadowPetalColors.length)],
        sway: moving ? math.sin(2 * math.pi * (cycle * 4 + i * 0.1)) * 0.3 : 0,
      );
    }
  }

  @override
  bool shouldRepaint(NatureIslandPainter old) =>
      old.cycle != cycle || old.moving != moving;
}
