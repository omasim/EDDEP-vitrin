import 'dart:math' as math;
import 'package:flutter/rendering.dart';

const Color _ink = Color(0xFF4A3B5C);

/// Draws a friendly, softly rounded child standing with [feet] at the bottom
/// centre. [height] is the whole figure. Hands rest at the sides unless
/// [leftHand] / [rightHand] give canvas positions they should reach for.
///
/// "Left" and "right" refer to the viewer's left and right.
void drawChild(
  Canvas canvas, {
  required Offset feet,
  required double height,
  required Color skin,
  required Color hair,
  required Color top,
  required Color bottom,
  bool dress = false,
  bool pigtails = false,
  Offset? leftHand,
  Offset? rightHand,
}) {
  final double h = height;
  final double headR = h * 0.21;
  final Offset head = feet + Offset(0, -h + headR);

  // Legs.
  final Paint legPaint = Paint()..color = dress ? skin : bottom;
  for (final double side in <double>[-1, 1]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: feet + Offset(side * h * 0.09, -h * 0.13),
          width: h * 0.11,
          height: h * 0.26,
        ),
        Radius.circular(h * 0.05),
      ),
      legPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: feet + Offset(side * h * 0.1, -h * 0.015),
        width: h * 0.16,
        height: h * 0.07,
      ),
      Paint()..color = const Color(0xFFB39BD8),
    );
  }

  // Body.
  final Paint bodyPaint = Paint()..color = top;
  if (dress) {
    canvas.drawPath(
      Path()
        ..moveTo(feet.dx - h * 0.17, feet.dy - h * 0.62)
        ..lineTo(feet.dx + h * 0.17, feet.dy - h * 0.62)
        ..quadraticBezierTo(
          feet.dx + h * 0.3,
          feet.dy - h * 0.3,
          feet.dx + h * 0.28,
          feet.dy - h * 0.2,
        )
        ..lineTo(feet.dx - h * 0.28, feet.dy - h * 0.2)
        ..quadraticBezierTo(
          feet.dx - h * 0.3,
          feet.dy - h * 0.3,
          feet.dx - h * 0.17,
          feet.dy - h * 0.62,
        )
        ..close(),
      bodyPaint,
    );
  } else {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          feet.dx - h * 0.19,
          feet.dy - h * 0.66,
          feet.dx + h * 0.19,
          feet.dy - h * 0.26,
        ),
        Radius.circular(h * 0.11),
      ),
      bodyPaint,
    );
  }

  // Arms.
  final Paint arm = Paint()
    ..color = top
    ..style = PaintingStyle.stroke
    ..strokeWidth = h * 0.1
    ..strokeCap = StrokeCap.round;
  final Offset shoulderL = feet + Offset(-h * 0.18, -h * 0.6);
  final Offset shoulderR = feet + Offset(h * 0.18, -h * 0.6);
  final Offset handL = leftHand ?? feet + Offset(-h * 0.25, -h * 0.36);
  final Offset handR = rightHand ?? feet + Offset(h * 0.25, -h * 0.36);
  canvas.drawLine(shoulderL, handL, arm);
  canvas.drawLine(shoulderR, handR, arm);
  final Paint hand = Paint()..color = skin;
  canvas.drawCircle(handL, h * 0.06, hand);
  canvas.drawCircle(handR, h * 0.06, hand);

  // Head and hair.
  if (pigtails) {
    for (final double side in <double>[-1, 1]) {
      canvas.drawCircle(
        head + Offset(side * headR * 1.05, headR * 0.15),
        headR * 0.32,
        Paint()..color = hair,
      );
    }
  }
  canvas.drawCircle(head, headR, Paint()..color = skin);
  canvas.drawArc(
    Rect.fromCircle(center: head, radius: headR * 1.04),
    math.pi * 1.02,
    math.pi * 0.96,
    true,
    Paint()..color = hair,
  );

  // Face.
  final Paint eye = Paint()..color = _ink;
  for (final double side in <double>[-1, 1]) {
    canvas.drawCircle(
      head + Offset(side * headR * 0.38, headR * 0.12),
      headR * 0.09,
      eye,
    );
    canvas.drawCircle(
      head + Offset(side * headR * 0.58, headR * 0.42),
      headR * 0.17,
      Paint()..color = const Color(0xFFFF9EB0).withValues(alpha: 0.45),
    );
  }
  canvas.drawArc(
    Rect.fromCenter(
      center: head + Offset(0, headR * 0.36),
      width: headR * 0.6,
      height: headR * 0.38,
    ),
    0.15,
    math.pi - 0.3,
    false,
    Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, headR * 0.075)
      ..strokeCap = StrokeCap.round,
  );
}
