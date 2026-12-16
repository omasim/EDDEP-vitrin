import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import 'island_base.dart';

/// Dua Bahçesi: a starry night sky above a quiet garden with glowing
/// lanterns. Nothing sacred is depicted.
class PrayerIslandPainter extends CustomPainter {
  const PrayerIslandPainter({required this.cycle, required this.moving});

  final double cycle;
  final bool moving;

  static const IslandPalette palette = IslandPalette(
    surface: Color(0xFFA5B1E4),
    surfaceLight: Color(0xFFC3CBF0),
    soil: Color(0xFFC9BDE4),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    _paintNightDome(canvas, w, h);
    paintIslandBase(
      canvas,
      Offset.zero & size,
      palette,
      cycle: cycle,
      moving: moving,
    );

    // Stone path.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.66),
        width: w * 0.42,
        height: h * 0.07,
      ),
      Paint()..color = const Color(0xFFE6E0F5).withValues(alpha: 0.85),
    );

    _paintLavender(canvas, w, h);
    _paintLantern(canvas, Offset(w * 0.3, h * 0.6), h * 0.2, 0);
    _paintLantern(canvas, Offset(w * 0.5, h * 0.55), h * 0.25, 1);
    _paintLantern(canvas, Offset(w * 0.7, h * 0.6), h * 0.2, 2);
  }

  void _paintNightDome(Canvas canvas, double w, double h) {
    final Offset c = Offset(w * 0.5, h * 0.3);
    final double radius = h * 0.36;
    final Rect rect = Rect.fromCircle(center: c, radius: radius);
    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFF4B5AA6), Color(0xFF8577BE)],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    final math.Random random = math.Random(8);
    for (int i = 0; i < 16; i++) {
      final double angle = random.nextDouble() * 2 * math.pi;
      final double dist = math.sqrt(random.nextDouble()) * radius * 0.92;
      final double twinkle = moving
          ? 0.5 + 0.5 * math.sin(2 * math.pi * (cycle * (2 + i % 3) + i * 0.11))
          : 0.85;
      canvas.drawCircle(
        c + Offset(math.cos(angle), math.sin(angle)) * dist,
        h * (0.008 + 0.008 * random.nextDouble()),
        Paint()
          ..color = const Color(
            0xFFFFF6D6,
          ).withValues(alpha: 0.4 + 0.6 * twinkle),
      );
    }
    final Path moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(
        Rect.fromCircle(
          center: c + Offset(radius * 0.38, -radius * 0.32),
          radius: radius * 0.2,
        ),
      ),
      Path()..addOval(
        Rect.fromCircle(
          center: c + Offset(radius * 0.48, -radius * 0.38),
          radius: radius * 0.18,
        ),
      ),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFFFF1C2));
    canvas.restore();
  }

  void _paintLavender(Canvas canvas, double w, double h) {
    final math.Random random = math.Random(4);
    final Paint stem = Paint()
      ..color = const Color(0xFF8FB08F)
      ..strokeWidth = h * 0.012
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 10; i++) {
      final double side = i.isEven ? -1 : 1;
      final double x = w * 0.5 + side * w * (0.2 + 0.2 * random.nextDouble());
      final double y = h * (0.58 + 0.06 * random.nextDouble());
      final double sway = moving
          ? math.sin(2 * math.pi * (cycle * 3 + i * 0.1)) * h * 0.008
          : 0;
      final double tall = h * (0.08 + 0.04 * random.nextDouble());
      canvas.drawLine(Offset(x, y), Offset(x + sway, y - tall), stem);
      for (int k = 0; k < 3; k++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + sway, y - tall - k * h * 0.02),
            width: h * 0.03,
            height: h * 0.026,
          ),
          Paint()..color = const Color(0xFFB79CE0),
        );
      }
    }
  }

  void _paintLantern(Canvas canvas, Offset base, double height, int index) {
    final double glow = moving
        ? 0.75 + 0.25 * math.sin(2 * math.pi * (cycle * 3 + index * 0.33))
        : 0.85;
    final Offset top = base + Offset(0, -height);
    canvas.drawLine(
      base,
      top,
      Paint()
        ..color = const Color(0xFF7C7099)
        ..strokeWidth = height * 0.045
        ..strokeCap = StrokeCap.round,
    );
    final Rect body = Rect.fromCenter(
      center: top + Offset(0, height * 0.02),
      width: height * 0.3,
      height: height * 0.36,
    );
    canvas.drawCircle(
      body.center,
      height * 0.55,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                const Color(0xFFFFE3A0).withValues(alpha: 0.55 * glow),
                const Color(0x00FFE3A0),
              ],
            ).createShader(
              Rect.fromCircle(center: body.center, radius: height * 0.55),
            ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(height * 0.1)),
      Paint()
        ..color = Color.lerp(
          const Color(0xFFFFD98A),
          const Color(0xFFFFF0B8),
          glow,
        )!,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: body.topCenter + Offset(0, -height * 0.02),
          width: height * 0.36,
          height: height * 0.07,
        ),
        Radius.circular(height * 0.03),
      ),
      Paint()..color = const Color(0xFF7C7099),
    );
  }

  @override
  bool shouldRepaint(PrayerIslandPainter old) =>
      old.cycle != cycle || old.moving != moving;
}
