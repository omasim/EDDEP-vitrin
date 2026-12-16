import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import 'child_drawing.dart';
import 'island_base.dart';

/// Güzel Davranışlar Dünyası: two children carry a basket of apples together.
class KindnessIslandPainter extends CustomPainter {
  const KindnessIslandPainter({required this.cycle, required this.moving});

  final double cycle;
  final bool moving;

  static const IslandPalette palette = IslandPalette(
    surface: Color(0xFFD3E8A2),
    surfaceLight: Color(0xFFE8F3BF),
    soil: Color(0xFFEBC7A0),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final double w = size.width;
    final double h = size.height;
    paintIslandBase(canvas, r, palette, cycle: cycle, moving: moving);

    // Winding path.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.66),
        width: w * 0.5,
        height: h * 0.08,
      ),
      Paint()..color = const Color(0xFFF5DEB3).withValues(alpha: 0.85),
    );

    _paintTree(canvas, w, h);

    final double feetY = h * 0.66;
    final Offset basketCentre = Offset(w * 0.5, h * 0.565);
    final double basketW = w * 0.2;
    final double basketH = h * 0.09;
    final Offset leftHandle =
        basketCentre + Offset(-basketW * 0.5, -basketH * 0.15);
    final Offset rightHandle =
        basketCentre + Offset(basketW * 0.5, -basketH * 0.15);

    drawChild(
      canvas,
      feet: Offset(w * 0.3, feetY),
      height: h * 0.4,
      skin: const Color(0xFFF6D3B3),
      hair: const Color(0xFF8A5A3C),
      top: const Color(0xFFFFB8CB),
      bottom: const Color(0xFFFFB8CB),
      dress: true,
      pigtails: true,
      rightHand: leftHandle,
    );
    drawChild(
      canvas,
      feet: Offset(w * 0.7, feetY),
      height: h * 0.33,
      skin: const Color(0xFFD9A47A),
      hair: const Color(0xFF3F3346),
      top: const Color(0xFFB8E0F5),
      bottom: const Color(0xFFCDB8F5),
      leftHand: rightHandle,
    );

    _paintBasket(canvas, basketCentre, basketW, basketH);
    _paintHeart(canvas, w, h);
  }

  void _paintTree(Canvas canvas, double w, double h) {
    final Offset base = Offset(w * 0.88, h * 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          base.dx - h * 0.02,
          base.dy - h * 0.14,
          h * 0.04,
          h * 0.14,
        ),
        Radius.circular(h * 0.02),
      ),
      Paint()..color = const Color(0xFFC49A76),
    );
    final Paint leaves = Paint()..color = const Color(0xFFB7DDA0);
    canvas.drawCircle(base + Offset(0, -h * 0.22), h * 0.1, leaves);
    canvas.drawCircle(base + Offset(-h * 0.07, -h * 0.17), h * 0.07, leaves);
    canvas.drawCircle(base + Offset(h * 0.07, -h * 0.17), h * 0.07, leaves);
  }

  void _paintBasket(Canvas canvas, Offset c, double bw, double bh) {
    final Paint apple = Paint()..color = const Color(0xFFF29C9C);
    final Paint gold = Paint()..color = const Color(0xFFFFCB8A);
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        c + Offset((i - 1) * bw * 0.26, -bh * 0.5),
        bh * 0.28,
        i == 1 ? gold : apple,
      );
    }
    final Path basket = Path()
      ..moveTo(c.dx - bw * 0.5, c.dy - bh * 0.3)
      ..lineTo(c.dx + bw * 0.5, c.dy - bh * 0.3)
      ..lineTo(c.dx + bw * 0.4, c.dy + bh * 0.5)
      ..lineTo(c.dx - bw * 0.4, c.dy + bh * 0.5)
      ..close();
    canvas.drawPath(basket, Paint()..color = const Color(0xFFD9A46E));
    canvas.drawLine(
      Offset(c.dx - bw * 0.45, c.dy + bh * 0.1),
      Offset(c.dx + bw * 0.45, c.dy + bh * 0.1),
      Paint()
        ..color = const Color(0xFFBF8A57)
        ..strokeWidth = bh * 0.14,
    );
  }

  void _paintHeart(Canvas canvas, double w, double h) {
    final double bob = moving ? math.sin(2 * math.pi * cycle * 3) : 0;
    final double pulse = moving
        ? 1 + 0.06 * math.sin(2 * math.pi * cycle * 6)
        : 1;
    final Offset c = Offset(w * 0.5, h * 0.3 + bob * h * 0.012);
    final double s = h * 0.075 * pulse;
    final Path heart = Path()
      ..moveTo(c.dx, c.dy + s)
      ..cubicTo(
        c.dx - s * 1.6,
        c.dy - s * 0.2,
        c.dx - s * 0.7,
        c.dy - s * 1.3,
        c.dx,
        c.dy - s * 0.4,
      )
      ..cubicTo(
        c.dx + s * 0.7,
        c.dy - s * 1.3,
        c.dx + s * 1.6,
        c.dy - s * 0.2,
        c.dx,
        c.dy + s,
      )
      ..close();
    canvas.drawPath(heart, Paint()..color = const Color(0xFFFF9EB6));
  }

  @override
  bool shouldRepaint(KindnessIslandPainter old) =>
      old.cycle != cycle || old.moving != moving;
}
