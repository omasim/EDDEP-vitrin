import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../../world_map/presentation/painting/nature_motifs.dart';

/// Soft glow that invites the child to touch the flower. [amount] (0..1)
/// rises and falls once.
class FlowerGlowPainter extends CustomPainter {
  const FlowerGlowPainter({required this.centre, required this.amount});

  /// Centre in the painter's own coordinates.
  final Offset centre;
  final double amount;

  @override
  void paint(Canvas canvas, Size size) {
    if (amount <= 0) return;
    final double radius = size.shortestSide * 0.32;
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFE6B0).withValues(alpha: 0.55 * amount),
            const Color(0x00FFE6B0),
          ],
        ).createShader(Rect.fromCircle(center: centre, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(FlowerGlowPainter old) =>
      old.centre != centre || old.amount != amount;
}

/// Little lights that drift up from the flower after a touch. [progress] runs
/// 0 → 1 once.
class FlowerSparklePainter extends CustomPainter {
  const FlowerSparklePainter({required this.centre, required this.progress});

  final Offset centre;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final double unit = size.shortestSide;
    final double fade = math.sin(math.pi * progress);
    for (int i = 0; i < 14; i++) {
      final double angle = i * 2.399963; // golden angle spreads them evenly
      final double spread = 0.05 + 0.1 * ((i * 37) % 10) / 10;
      final Offset start =
          centre +
          Offset(math.cos(angle), math.sin(angle) * 0.4) * unit * spread;
      final Offset p =
          start +
          Offset(
            math.sin(progress * 3 + i) * unit * 0.01,
            -progress * unit * (0.12 + 0.1 * (i % 4) / 4),
          );
      canvas.drawCircle(
        p,
        unit * (0.006 + 0.004 * (i % 3)),
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFFFF1B0) : const Color(0xFFFFFFFF))
                  .withValues(alpha: 0.9 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(FlowerSparklePainter old) =>
      old.centre != centre || old.progress != progress;
}

/// A luminous butterfly that rises out of the flower and flies up and away,
/// leaving a trail of light. [progress] runs 0 → 1 once.
class LuminousButterflyPainter extends CustomPainter {
  const LuminousButterflyPainter({required this.progress, required this.from});

  final double progress;

  /// Where the flight starts, in the painter's coordinates.
  final Offset from;

  Offset _position(double p, Size size) {
    final double rise = Curves.easeIn.transform(p);
    return Offset(
      from.dx -
          size.width * 0.18 * p +
          math.sin(p * math.pi * 3) * size.width * 0.05,
      from.dy - (from.dy + size.height * 0.12) * rise,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final double unit = size.shortestSide;
    for (int i = 6; i >= 1; i--) {
      final double p = (progress - i * 0.03).clamp(0.0, 1.0);
      canvas.drawCircle(
        _position(p, size),
        unit * (0.012 - i * 0.001),
        Paint()
          ..color = const Color(0xFFFFF1B0).withValues(alpha: 0.5 - i * 0.07),
      );
    }
    final Offset at = _position(progress, size);
    final double fade = (1 - progress).clamp(0.0, 1.0);
    canvas.drawCircle(
      at,
      unit * 0.16,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF1B0).withValues(alpha: 0.7 * fade + 0.2),
            const Color(0x00FFF1B0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: unit * 0.16)),
    );
    drawButterfly(
      canvas,
      at,
      unit * (0.12 + 0.05 * progress),
      flap: 0.4 + 0.6 * math.sin(progress * 60).abs(),
      wing: const Color(0xFFFFF3C4),
      wingAccent: const Color(0xFFFFD98A),
      angle: math.sin(progress * math.pi * 3) * 0.3,
    );
  }

  @override
  bool shouldRepaint(LuminousButterflyPainter old) =>
      old.progress != progress || old.from != from;
}
