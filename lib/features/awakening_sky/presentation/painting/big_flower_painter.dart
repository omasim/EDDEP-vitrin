import 'dart:math' as math;
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// Paints the big touchable flower: stem, leaves, petals and its bloom reaction.
///
/// The canvas is `headDiameter * 1.9` wide; the head centre is at
/// `(width / 2, headDiameter)` and the stem runs to the bottom edge.
class BigFlowerPainter extends CustomPainter {
  const BigFlowerPainter({
    required this.headDiameter,
    required this.sway,
    required this.bloom,
  });

  final double headDiameter;

  /// Gentle lean, in radians (small).
  final double sway;

  /// One-shot reaction progress: 0 = idle, then 0 → 1 after a touch.
  final double bloom;

  static const Color _petal = Color(0xFFFFB2C6);
  static const Color _petalInner = Color(0xFFFFD6E0);
  static const Color _centre = Color(0xFFFFD36B);
  static const Color _leaf = Color(0xFF8CCB8E);

  static Offset headCentre(Size size, double headDiameter) =>
      Offset(size.width / 2, headDiameter);

  @override
  void paint(Canvas canvas, Size size) {
    final double d = headDiameter;
    final Offset base = Offset(size.width / 2, size.height);
    final Offset head =
        headCentre(size, d) + Offset(math.sin(sway) * d * 0.25, 0);

    _paintStem(canvas, base, head, d);

    final bool reacting = bloom > 0 && bloom < 1;
    final double pulse = reacting ? math.sin(math.pi * bloom) : 0;
    final double turn = Curves.easeOut.transform(bloom) * 0.4;
    _paintGlow(canvas, head, d, pulse);
    _paintHead(canvas, head, d, 1 + 0.16 * pulse, turn);
    if (reacting) _paintSparkles(canvas, head, d);
  }

  void _paintStem(Canvas canvas, Offset base, Offset head, double d) {
    final Path stem = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(base.dx, (base.dy + head.dy) / 2, head.dx, head.dy);
    canvas.drawPath(
      stem,
      Paint()
        ..color = _leaf
        ..style = PaintingStyle.stroke
        ..strokeWidth = d * 0.1
        ..strokeCap = StrokeCap.round,
    );
    final Paint leaf = Paint()..color = _leaf;
    final double y = head.dy + (base.dy - head.dy) * 0.55;
    for (final double side in <double>[-1, 1]) {
      final Offset root = Offset(base.dx + (head.dx - base.dx) * 0.45, y);
      canvas.drawPath(
        Path()
          ..moveTo(root.dx, root.dy)
          ..quadraticBezierTo(
            root.dx + side * d * 0.3,
            root.dy - d * 0.5,
            root.dx + side * d * 0.62,
            root.dy - d * 0.18,
          )
          ..quadraticBezierTo(
            root.dx + side * d * 0.3,
            root.dy + d * 0.02,
            root.dx,
            root.dy,
          ),
        leaf,
      );
    }
  }

  void _paintGlow(Canvas canvas, Offset head, double d, double pulse) {
    final double radius = d * (0.9 + 0.4 * pulse);
    canvas.drawCircle(
      head,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF3C4).withValues(alpha: 0.25 + 0.5 * pulse),
            const Color(0x00FFF3C4),
          ],
        ).createShader(Rect.fromCircle(center: head, radius: radius)),
    );
  }

  void _paintHead(
    Canvas canvas,
    Offset head,
    double d,
    double scale,
    double turn,
  ) {
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(turn);
    canvas.scale(scale);
    const int petals = 8;
    final Paint outer = Paint()..color = _petal;
    final Paint inner = Paint()..color = _petalInner;
    for (int i = 0; i < petals; i++) {
      canvas.save();
      canvas.rotate(i * 2 * math.pi / petals);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -d * 0.27),
          width: d * 0.3,
          height: d * 0.46,
        ),
        outer,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -d * 0.27),
          width: d * 0.14,
          height: d * 0.3,
        ),
        inner,
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, d * 0.2, Paint()..color = _centre);
    canvas.drawCircle(
      Offset(-d * 0.05, -d * 0.05),
      d * 0.06,
      Paint()..color = const Color(0xFFFFEBB0),
    );
    canvas.restore();
  }

  void _paintSparkles(Canvas canvas, Offset head, double d) {
    final double fade = 1 - bloom;
    final double spread = Curves.easeOut.transform(bloom);
    const int count = 10;
    for (int i = 0; i < count; i++) {
      final double angle = i * 2 * math.pi / count + 0.3;
      final double radius = d * (0.55 + 0.7 * spread);
      canvas.drawCircle(
        head + Offset(math.cos(angle), math.sin(angle)) * radius,
        d * (0.035 + 0.02 * (i % 3)) * (0.6 + fade),
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFFFF1B0) : const Color(0xFFFFFFFF))
                  .withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(BigFlowerPainter old) =>
      old.sway != sway ||
      old.bloom != bloom ||
      old.headDiameter != headDiameter;
}
