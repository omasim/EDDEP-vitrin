import 'dart:math' as math;
import 'package:flutter/rendering.dart';

import '../../../awakening_sky/presentation/painting/big_flower_painter.dart';
import '../../../world_map/presentation/painting/nature_motifs.dart';
import '../../domain/nature_activity.dart';

/// Background tint of each activity card.
Color cardColorFor(NatureActivity activity) => switch (activity) {
  NatureActivity.flowerDiscovery => const Color(0xFFFFE1EA),
  NatureActivity.butterflyGame => const Color(0xFFE9E0FA),
  NatureActivity.treeStory => const Color(0xFFDDF1D5),
  NatureActivity.birdSounds => const Color(0xFFDDEFFA),
  NatureActivity.sunAndRain => const Color(0xFFFFF0C9),
};

/// Picture on an activity card, painted into a square. [cycle] (0..1) drives
/// calm motion when [moving].
class ActivityArtPainter extends CustomPainter {
  const ActivityArtPainter({
    required this.activity,
    required this.cycle,
    required this.moving,
  });

  final NatureActivity activity;
  final double cycle;
  final bool moving;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    switch (activity) {
      case NatureActivity.flowerDiscovery:
        _flower(canvas, s);
      case NatureActivity.butterflyGame:
        _butterflies(canvas, s);
      case NatureActivity.treeStory:
        _tree(canvas, s);
      case NatureActivity.birdSounds:
        _bird(canvas, s);
      case NatureActivity.sunAndRain:
        _sunAndRain(canvas, s);
    }
    canvas.restore();
  }

  double _wave(double multiple, [double phase = 0]) =>
      moving ? math.sin(2 * math.pi * (cycle * multiple + phase)) : 0;

  void _flower(Canvas canvas, double s) {
    final double head = s * 0.5;
    canvas.save();
    canvas.translate(s / 2 - head * 0.95, s * 0.06);
    BigFlowerPainter(
      headDiameter: head,
      sway: _wave(3) * 0.1,
      bloom: 0,
    ).paint(canvas, Size(head * 1.9, s * 0.94));
    canvas.restore();
  }

  void _butterflies(Canvas canvas, double s) {
    final double flap = moving
        ? 0.45 + 0.55 * math.sin(2 * math.pi * cycle * 24).abs()
        : 0.85;
    drawButterfly(
      canvas,
      Offset(s * 0.5 + _wave(2) * s * 0.03, s * 0.48 + _wave(3) * s * 0.03),
      s * 0.52,
      flap: flap,
      wing: const Color(0xFFCDB8F5),
      wingAccent: const Color(0xFFFFB2C6),
      angle: _wave(2) * 0.1,
    );
    drawButterfly(
      canvas,
      Offset(s * 0.2, s * 0.25 + _wave(2, 0.3) * s * 0.02),
      s * 0.2,
      flap: flap,
      wing: const Color(0xFFFFD98A),
      wingAccent: const Color(0xFFFFEBB8),
      angle: -0.3,
    );
    drawButterfly(
      canvas,
      Offset(s * 0.8, s * 0.78 + _wave(3, 0.6) * s * 0.02),
      s * 0.18,
      flap: flap,
      wing: const Color(0xFFB8E0F5),
      wingAccent: const Color(0xFFE0F1FA),
      angle: 0.3,
    );
  }

  void _tree(Canvas canvas, double s) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.5, s * 0.9),
        width: s * 0.7,
        height: s * 0.1,
      ),
      Paint()..color = const Color(0xFFB8DDA8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(s * 0.44, s * 0.5, s * 0.56, s * 0.9),
        Radius.circular(s * 0.05),
      ),
      Paint()..color = const Color(0xFFC49A76),
    );
    final double sway = _wave(3) * s * 0.008;
    final Paint leaves = Paint()..color = const Color(0xFF9CCB8A);
    canvas.drawCircle(Offset(s * 0.5 + sway, s * 0.34), s * 0.25, leaves);
    canvas.drawCircle(Offset(s * 0.3 + sway, s * 0.47), s * 0.17, leaves);
    canvas.drawCircle(Offset(s * 0.7 + sway, s * 0.47), s * 0.17, leaves);
    final Paint apple = Paint()..color = const Color(0xFFF29C9C);
    for (final Offset a in <Offset>[
      Offset(s * 0.4, s * 0.3),
      Offset(s * 0.6, s * 0.38),
      Offset(s * 0.32, s * 0.5),
      Offset(s * 0.68, s * 0.5),
    ]) {
      canvas.drawCircle(a + Offset(sway, 0), s * 0.03, apple);
    }
  }

  void _bird(Canvas canvas, double s) {
    final double bob = _wave(3) * s * 0.01;
    canvas.save();
    canvas.translate(0, bob);
    canvas.drawLine(
      Offset(s * 0.16, s * 0.76),
      Offset(s * 0.84, s * 0.76),
      Paint()
        ..color = const Color(0xFFC49A76)
        ..strokeWidth = s * 0.035
        ..strokeCap = StrokeCap.round,
    );
    // Tail, body, head.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.27, s * 0.6),
        width: s * 0.26,
        height: s * 0.1,
      ),
      Paint()..color = const Color(0xFF7FA6D9),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.5, s * 0.56),
        width: s * 0.44,
        height: s * 0.34,
      ),
      Paint()..color = const Color(0xFF9CC3EE),
    );
    canvas.drawCircle(
      Offset(s * 0.66, s * 0.4),
      s * 0.13,
      Paint()..color = const Color(0xFF9CC3EE),
    );
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.77, s * 0.37)
        ..lineTo(s * 0.88, s * 0.415)
        ..lineTo(s * 0.77, s * 0.45)
        ..close(),
      Paint()..color = const Color(0xFFFFB86B),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.48, s * 0.56),
        width: s * 0.24,
        height: s * 0.16,
      ),
      Paint()..color = const Color(0xFF7FA6D9),
    );
    canvas.drawCircle(
      Offset(s * 0.69, s * 0.38),
      s * 0.022,
      Paint()..color = const Color(0xFF4A3B5C),
    );
    canvas.restore();

    // Sound arcs.
    for (int i = 0; i < 3; i++) {
      final double alpha = moving
          ? 0.35 +
                0.65 *
                    (0.5 + 0.5 * math.sin(2 * math.pi * (cycle * 6 - i * 0.16)))
          : 0.8;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(s * 0.86, s * 0.4),
          width: s * (0.1 + 0.08 * i),
          height: s * (0.1 + 0.08 * i),
        ),
        -0.9,
        1.8,
        false,
        Paint()
          ..color = const Color(0xFFB39BD8).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.018
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _sunAndRain(Canvas canvas, double s) {
    final Offset sun = Offset(s * 0.34, s * 0.34);
    final double spin = moving ? cycle * 2 * math.pi : 0;
    final Paint ray = Paint()
      ..color = const Color(0xFFFFD36B)
      ..strokeWidth = s * 0.03
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 10; i++) {
      final double a = i * 2 * math.pi / 10 + spin * 0.1;
      canvas.drawLine(
        sun + Offset(math.cos(a), math.sin(a)) * s * 0.21,
        sun + Offset(math.cos(a), math.sin(a)) * s * 0.29,
        ray,
      );
    }
    canvas.drawCircle(sun, s * 0.17, Paint()..color = const Color(0xFFFFE08A));

    final Paint cloud = Paint()..color = const Color(0xFFFFFFFF);
    final Offset c = Offset(s * 0.58, s * 0.5);
    canvas.drawOval(
      Rect.fromCenter(center: c, width: s * 0.58, height: s * 0.17),
      cloud,
    );
    canvas.drawCircle(c + Offset(-s * 0.12, -s * 0.06), s * 0.11, cloud);
    canvas.drawCircle(c + Offset(s * 0.04, -s * 0.11), s * 0.14, cloud);
    canvas.drawCircle(c + Offset(s * 0.17, -s * 0.05), s * 0.1, cloud);

    for (int i = 0; i < 3; i++) {
      final double t = moving ? (cycle * 4 + i / 3) % 1 : i / 3;
      final double x = s * (0.46 + 0.12 * i);
      final double y = s * (0.6 + 0.24 * t);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: s * 0.035,
          height: s * 0.075,
        ),
        Paint()..color = const Color(0xFF8EC5EE).withValues(alpha: 1 - t * 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(ActivityArtPainter old) =>
      old.activity != activity || old.cycle != cycle || old.moving != moving;
}
