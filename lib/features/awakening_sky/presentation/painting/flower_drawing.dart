import 'dart:math' as math;
import 'package:flutter/painting.dart';

/// Pastel colours shared by the small meadow flowers.
const List<Color> meadowPetalColors = <Color>[
  Color(0xFFFFB8CB),
  Color(0xFFFFE08A),
  Color(0xFFCDB8F5),
  Color(0xFFFFFFFF),
  Color(0xFFFFCBA4),
  Color(0xFFB8E0F5),
];

const Color _stemColor = Color(0xFF7FB77E);
const Color _flowerCentreColor = Color(0xFFFFD36B);

/// Draws one small flower whose stem starts at [base] and is [height] tall.
/// [sway] (radians-ish, small) leans the flower sideways.
void drawSmallFlower(
  Canvas canvas, {
  required Offset base,
  required double height,
  required Color petal,
  double sway = 0,
}) {
  final Offset head = base + Offset(math.sin(sway) * height * 0.12, -height);
  final Paint stem = Paint()
    ..color = _stemColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(2, height * 0.06)
    ..strokeCap = StrokeCap.round;
  final Path path = Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(base.dx, base.dy - height * 0.55, head.dx, head.dy);
  canvas.drawPath(path, stem);

  final double r = height * 0.16;
  final Paint petalPaint = Paint()..color = petal;
  for (int i = 0; i < 5; i++) {
    final double a = i * 2 * math.pi / 5;
    canvas.drawCircle(
      head + Offset(math.cos(a), math.sin(a)) * r,
      r * 0.85,
      petalPaint,
    );
  }
  canvas.drawCircle(head, r * 0.7, Paint()..color = _flowerCentreColor);
}
