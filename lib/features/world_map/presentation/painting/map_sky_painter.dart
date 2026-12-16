import 'dart:math' as math;
import 'package:flutter/rendering.dart';

/// Colours of a world's sky.
class SkyPalette {
  const SkyPalette({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.cloud,
    this.stars = false,
  });

  final Color top;
  final Color middle;
  final Color bottom;
  final Color cloud;

  /// Draws a few quiet stars (used for the night garden).
  final bool stars;

  static const SkyPalette morning = SkyPalette(
    top: Color(0xFFB9E1F5),
    middle: Color(0xFFE4F3FA),
    bottom: Color(0xFFFFF0DA),
    cloud: Color(0xFFFFFFFF),
  );

  static const SkyPalette warmDay = SkyPalette(
    top: Color(0xFFCDE6F5),
    middle: Color(0xFFFCEFD8),
    bottom: Color(0xFFFFDFC0),
    cloud: Color(0xFFFFFAF2),
  );

  static const SkyPalette dusk = SkyPalette(
    top: Color(0xFF5B65B0),
    middle: Color(0xFF8E88C8),
    bottom: Color(0xFFD6B9DD),
    cloud: Color(0xFFE9DFF5),
    stars: true,
  );
}

/// Soft pastel sky with slowly drifting clouds. [cycle] is a looping clock
/// (0..1); clouds move a whole number of laps per loop so it repeats
/// seamlessly.
class MapSkyPainter extends CustomPainter {
  MapSkyPainter({
    required this.palette,
    required this.cycle,
    required this.moving,
  });

  final SkyPalette palette;
  final double cycle;
  final bool moving;

  // (x fraction, y fraction, scale, laps per loop, opacity)
  static const List<(double, double, double, int, double)> _clouds =
      <(double, double, double, int, double)>[
        (0.08, 0.06, 1.0, 1, 0.9),
        (0.7, 0.14, 0.8, 2, 0.75),
        (0.3, 0.33, 1.2, 1, 0.8),
        (0.9, 0.5, 0.9, 1, 0.7),
        (0.15, 0.62, 1.0, 2, 0.75),
        (0.6, 0.9, 1.3, 1, 0.8),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[palette.top, palette.middle, palette.bottom],
          stops: const <double>[0, 0.55, 1],
        ).createShader(rect),
    );

    if (palette.stars) _paintStars(canvas, size);

    final double unit = math.min(size.width, size.height);
    for (final (double x, double y, double s, int laps, double o) in _clouds) {
      final double cloudW = unit * 0.5 * s;
      final double span = size.width + cloudW * 2;
      final double drift = moving ? cycle * laps * span : 0;
      final double cx = ((x * size.width + cloudW + drift) % span) - cloudW;
      _cloud(
        canvas,
        Offset(cx, y * size.height),
        cloudW,
        palette.cloud.withValues(alpha: o * 0.7),
      );
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final math.Random random = math.Random(3);
    for (int i = 0; i < 26; i++) {
      final double twinkle = moving
          ? 0.55 +
                0.45 * math.sin(2 * math.pi * (cycle * (2 + i % 3) + i * 0.13))
          : 0.8;
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.6,
        ),
        1.2 + random.nextDouble() * 1.6,
        Paint()
          ..color = const Color(0xFFFFF6D6).withValues(alpha: 0.7 * twinkle),
      );
    }
  }

  static void _cloud(Canvas canvas, Offset c, double width, Color color) {
    final Paint paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.03);
    final double u = width / 6;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: u * 6, height: u * 1.7),
      paint,
    );
    canvas.drawCircle(c + Offset(-u * 1.3, -u * 0.55), u * 1.15, paint);
    canvas.drawCircle(c + Offset(u * 0.2, -u * 0.95), u * 1.5, paint);
    canvas.drawCircle(c + Offset(u * 1.7, -u * 0.4), u * 1.0, paint);
  }

  @override
  bool shouldRepaint(MapSkyPainter old) =>
      old.palette != palette || old.cycle != cycle || old.moving != moving;
}
