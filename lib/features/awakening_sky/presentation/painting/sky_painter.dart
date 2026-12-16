import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// Paints the whole scene background gradient, the rising sun and the clouds.
///
/// [light] goes 0 → 1 as morning arrives; [cycle] is the looping ambient clock
/// (0..1) that moves the clouds. The painter covers a canvas two viewports
/// tall; the sky lives in the upper half.
class SkyPainter extends CustomPainter {
  SkyPainter({required this.light, required this.cycle, required this.moving});

  final double light;
  final double cycle;
  final bool moving;

  static const Color _duskTop = Color(0xFFA3A9DA);
  static const Color _duskMid = Color(0xFFE0B9D8);
  static const Color _duskLow = Color(0xFFF6C8B4);
  static const Color _dayTop = Color(0xFF9FD8F2);
  static const Color _dayMid = Color(0xFFD3EEF8);
  static const Color _dayLow = Color(0xFFFFF0D4);

  // (x fraction, y fraction of a viewport, scale, laps per cycle, opacity)
  static const List<(double, double, double, int, double)> _clouds =
      <(double, double, double, int, double)>[
        (0.10, 0.16, 1.0, 1, 0.92),
        (0.62, 0.10, 0.7, 2, 0.75),
        (0.35, 0.36, 1.3, 1, 0.9),
        (0.85, 0.48, 0.9, 1, 0.85),
        (0.05, 0.62, 0.7, 2, 0.7),
        (0.55, 0.74, 1.1, 1, 0.9),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height / 2;
    final double e = Curves.easeInOut.transform(light.clamp(0.0, 1.0));

    final Paint gradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color.lerp(_duskTop, _dayTop, e)!,
          Color.lerp(_duskMid, _dayMid, e)!,
          Color.lerp(_duskLow, _dayLow, e)!,
        ],
        stops: const <double>[0.0, 0.32, 0.55],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, gradient);

    _paintSun(canvas, w, h, e);
    for (final (double x, double y, double s, int laps, double o) in _clouds) {
      _paintCloud(canvas, w, h, x, y, s, laps, o, e);
    }
  }

  void _paintSun(Canvas canvas, double w, double h, double e) {
    final Offset centre = Offset(w * 0.7, h * (1.02 - 0.55 * e));
    final double radius = math.min(w, h) * 0.13;
    final Paint glow = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFF3C4).withValues(alpha: 0.85 * e + 0.15),
          const Color(0xFFFFE3A8).withValues(alpha: 0.35 * e),
          const Color(0x00FFE3A8),
        ],
        stops: const <double>[0.0, 0.35, 1.0],
      ).createShader(Rect.fromCircle(center: centre, radius: radius * 4.2));
    canvas.drawCircle(centre, radius * 4.2, glow);
    canvas.drawCircle(
      centre,
      radius,
      Paint()..color = const Color(0xFFFFF6D6).withValues(alpha: 0.6 + 0.4 * e),
    );
  }

  void _paintCloud(
    Canvas canvas,
    double w,
    double h,
    double xFrac,
    double yFrac,
    double scale,
    int laps,
    double opacity,
    double e,
  ) {
    final double cloudWidth = math.min(w, h) * 0.55 * scale;
    final double span = w + cloudWidth * 2;
    final double drift = moving ? cycle * laps * span : 0;
    final double x = ((xFrac * w + cloudWidth + drift) % span) - cloudWidth;
    final Offset centre = Offset(x, h * yFrac);
    final Color tint = Color.lerp(
      const Color(0xFFFFE1DA),
      const Color(0xFFFFFFFF),
      e,
    )!;
    final Paint paint = Paint()
      ..color = tint.withValues(alpha: opacity * (0.55 + 0.45 * e))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, cloudWidth * 0.03);

    final double u = cloudWidth / 6;
    canvas.drawOval(
      Rect.fromCenter(center: centre, width: u * 6, height: u * 1.7),
      paint,
    );
    canvas.drawCircle(centre + Offset(-u * 1.3, -u * 0.55), u * 1.15, paint);
    canvas.drawCircle(centre + Offset(u * 0.2, -u * 0.95), u * 1.5, paint);
    canvas.drawCircle(centre + Offset(u * 1.7, -u * 0.4), u * 1.0, paint);
  }

  @override
  bool shouldRepaint(SkyPainter old) =>
      old.light != light || old.cycle != cycle || old.moving != moving;
}
