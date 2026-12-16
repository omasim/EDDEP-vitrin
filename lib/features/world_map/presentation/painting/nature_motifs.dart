import 'dart:math' as math;
import 'package:flutter/rendering.dart';

/// A butterfly centred at [c]. [flap] (0.3..1) narrows the wings sideways.
void drawButterfly(
  Canvas canvas,
  Offset c,
  double size, {
  required double flap,
  required Color wing,
  required Color wingAccent,
  double angle = 0,
}) {
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(angle);
  final Paint upper = Paint()..color = wing;
  final Paint lower = Paint()..color = wingAccent;
  for (final double side in <double>[-1, 1]) {
    canvas.save();
    canvas.translate(side * size * 0.06, 0);
    canvas.save();
    canvas.translate(side * size * 0.42 * flap, -size * 0.22);
    canvas.rotate(side * 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size * 0.8 * flap,
        height: size * 0.7,
      ),
      upper,
    );
    canvas.restore();
    canvas.save();
    canvas.translate(side * size * 0.3 * flap, size * 0.3);
    canvas.rotate(-side * 0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: size * 0.55 * flap,
        height: size * 0.5,
      ),
      lower,
    );
    canvas.restore();
    canvas.restore();
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: size * 0.13,
        height: size * 0.8,
      ),
      Radius.circular(size * 0.07),
    ),
    Paint()..color = const Color(0xFF6B5B8C),
  );
  final Paint antenna = Paint()
    ..color = const Color(0xFF6B5B8C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1, size * 0.03)
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(
    Offset(0, -size * 0.38),
    Offset(-size * 0.14, -size * 0.6),
    antenna,
  );
  canvas.drawLine(
    Offset(0, -size * 0.38),
    Offset(size * 0.14, -size * 0.6),
    antenna,
  );
  canvas.restore();
}

/// A small gliding bird (two curved wings) centred at [c]; [flap] is -1..1.
void drawGlidingBird(
  Canvas canvas,
  Offset c,
  double size, {
  required double flap,
  required Color color,
}) {
  final Path wings = Path()
    ..moveTo(c.dx - size, c.dy - size * 0.15 * flap)
    ..quadraticBezierTo(
      c.dx - size * 0.45,
      c.dy - size * (0.55 + 0.3 * flap),
      c.dx,
      c.dy,
    )
    ..quadraticBezierTo(
      c.dx + size * 0.45,
      c.dy - size * (0.55 + 0.3 * flap),
      c.dx + size,
      c.dy - size * 0.15 * flap,
    );
  canvas.drawPath(
    wings,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}
