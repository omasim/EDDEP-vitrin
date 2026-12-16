import 'package:flutter/rendering.dart';

/// Layout constants shared by the balloon's back and front layers, as
/// fractions of the balloon height (H) and width (W = 0.66 H).
abstract final class BalloonGeometry {
  static const double basketTop = 0.8;
  static const double basketBottom = 0.98;
  static const double basketLeft = 0.27;
  static const double basketRight = 0.73;

  /// Lila's full height relative to H; only the part above the basket rim
  /// shows.
  static const double lilaHeight = 0.48;
  static const double lilaVisibleFraction = 0.6;
}

/// Envelope and ropes, drawn behind Lila.
class BalloonEnvelopePainter extends CustomPainter {
  const BalloonEnvelopePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect envelope = Rect.fromCenter(
      center: Offset(w / 2, h * 0.25),
      width: w,
      height: h * 0.5,
    );

    // Ropes.
    final Paint rope = Paint()
      ..color = const Color(0xFFA48A78)
      ..strokeWidth = w * 0.014
      ..strokeCap = StrokeCap.round;
    for (final double side in <double>[-1, 1]) {
      canvas.drawLine(
        Offset(w * (0.5 + side * 0.2), h * 0.46),
        Offset(w * (0.5 + side * 0.23), h * BalloonGeometry.basketTop),
        rope,
      );
    }

    canvas.save();
    canvas.clipPath(Path()..addOval(envelope));
    canvas.drawRect(envelope, Paint()..color = const Color(0xFFC9B3EA));
    canvas.drawOval(
      Rect.fromCenter(
        center: envelope.center,
        width: w * 0.68,
        height: envelope.height,
      ),
      Paint()..color = const Color(0xFFFFC8D8),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: envelope.center,
        width: w * 0.3,
        height: envelope.height,
      ),
      Paint()..color = const Color(0xFFFFF1B8),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: envelope.center + Offset(-w * 0.2, -h * 0.1),
        width: w * 0.16,
        height: h * 0.18,
      ),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35),
    );
    canvas.restore();

    // Neck between envelope and ropes.
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.5)
        ..lineTo(w * 0.62, h * 0.5)
        ..lineTo(w * 0.57, h * 0.55)
        ..lineTo(w * 0.43, h * 0.55)
        ..close(),
      Paint()..color = const Color(0xFFB39BD8),
    );
  }

  @override
  bool shouldRepaint(BalloonEnvelopePainter old) => false;
}

/// The basket's front, drawn over Lila's lower body.
class BalloonBasketPainter extends CustomPainter {
  const BalloonBasketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect basket = Rect.fromLTRB(
      w * BalloonGeometry.basketLeft,
      h * BalloonGeometry.basketTop,
      w * BalloonGeometry.basketRight,
      h * BalloonGeometry.basketBottom,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(basket, Radius.circular(h * 0.04)),
      Paint()..color = const Color(0xFFDDB88F),
    );
    final Paint weave = Paint()
      ..color = const Color(0xFFC29A6E)
      ..strokeWidth = h * 0.012;
    for (int i = 1; i <= 3; i++) {
      final double y = basket.top + basket.height * i / 4.2;
      canvas.drawLine(
        Offset(basket.left + h * 0.01, y),
        Offset(basket.right - h * 0.01, y),
        weave,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          basket.left - w * 0.015,
          basket.top - h * 0.012,
          basket.right + w * 0.015,
          basket.top + h * 0.034,
        ),
        Radius.circular(h * 0.02),
      ),
      Paint()..color = const Color(0xFFC79B6E),
    );
  }

  @override
  bool shouldRepaint(BalloonBasketPainter old) => false;
}
