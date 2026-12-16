import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../domain/story_world.dart';
import 'stage_common.dart';

/// "Uçurtma": Efe's kite is stuck in a branch, Mina's fell to the ground.
/// Both are helped, then everyone plays together.
class KiteStagePainter extends StagePainter {
  const KiteStagePainter({
    required super.state,
    required super.cycle,
    required super.moving,
    required super.grow,
  });

  static const List<String> _knotIds = <String>['knot1', 'knot2', 'knot3'];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    paintSky(
      canvas,
      size,
      const <Color>[Color(0xFFFFD9B8), Color(0xFFFFE9CF), Color(0xFFFFF3DE)],
      const <double>[0, 0.5, 0.8],
    );
    paintHill(canvas, size, h * 0.55, h * 0.03, const Color(0xFFE6C9A8), 1);
    paintHill(
      canvas,
      size,
      h * 0.66,
      h * 0.02,
      const Color(0xFFB7C98A),
      1.3,
      0.5,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.76, w, h * 0.24),
      Paint()..color = const Color(0xFFE8C9A0),
    );
    for (int i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromLTWH(
          w * (0.08 + i * 0.19),
          h * (0.86 + 0.03 * (i % 2)),
          w * 0.14,
          h * 0.04,
        ),
        Paint()..color = const Color(0xFFD9B98E),
      );
    }
    _tree(canvas, w, h);

    final Offset efeFeet = Offset(w * 0.24, h * 0.9);
    final Offset minaFeet = Offset(w * 0.76, h * 0.9);
    final double kidH = h * 0.44;
    final bool fly = inScene(const <String>['fly', 'turns', 'together', 'end']);
    final bool efeFree =
        fly ||
        has('efeHelped') ||
        state.scene == 'efeFree' ||
        state.scene == 'minaKite' && has('efeHelped');
    final bool minaFree = fly || has('minaHelped') || state.scene == 'minaFree';

    final Offset efeHand = efeFeet + Offset(kidH * 0.2, -kidH * 0.64);
    final Offset minaHand = minaFeet + Offset(-kidH * 0.2, -kidH * 0.6);

    // Characters (behind their kites' strings).
    paintCharacter(canvas, Speaker.efe, efeFeet, kidH, rightHand: efeHand);
    paintCharacter(
      canvas,
      Speaker.mina,
      minaFeet,
      kidH * 0.92,
      leftHand: minaFeet + Offset(-kidH * 0.2 * 0.92, -kidH * 0.6 * 0.92),
    );
    paintCharacter(canvas, Speaker.lila, Offset(w * 0.5, h * 0.96), kidH * 0.7);

    if (state.scene == 'together') {
      _together(canvas, w, h, efeHand, minaHand);
    } else if (fly) {
      _flying(canvas, w, h, efeHand, minaHand);
    } else {
      _efeKite(canvas, w, h, efeHand, efeFree);
      _minaKite(canvas, w, h, minaFree);
    }
    if (state.scene == 'end' || state.scene == 'together') {
      _hearts(canvas, w, h);
    }
  }

  void _tree(Canvas canvas, double w, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(w * 0.9, h * 0.3, w * 0.98, h * 0.82),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFFB98A62),
    );
    canvas.drawLine(
      Offset(w * 0.92, h * 0.42),
      Offset(w * 0.68, h * 0.33),
      Paint()
        ..color = const Color(0xFFB98A62)
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round,
    );
    final Paint leaves = Paint()..color = const Color(0xFF9CC48A);
    canvas.drawCircle(Offset(w * 0.9, h * 0.2), w * 0.17, leaves);
    canvas.drawCircle(Offset(w * 0.78, h * 0.28), w * 0.1, leaves);
    canvas.drawCircle(Offset(w * 0.97, h * 0.3), w * 0.09, leaves);
    canvas.drawCircle(
      Offset(w * 0.76, h * 0.33),
      w * 0.04,
      Paint()..color = const Color(0xFFB7D8A0),
    );
  }

  void _kite(
    Canvas canvas,
    Offset c,
    double size,
    double angle, {
    Color a = const Color(0xFFFFB2C6),
    Color b = const Color(0xFFB8E0F5),
    Color d = const Color(0xFFFFE08A),
  }) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.drawPath(
      Path()
        ..moveTo(0, -size)
        ..lineTo(size * 0.7, 0)
        ..lineTo(0, size * 1.1)
        ..lineTo(-size * 0.7, 0)
        ..close(),
      Paint()..color = a,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -size)
        ..lineTo(size * 0.7, 0)
        ..lineTo(0, 0)
        ..close(),
      Paint()..color = b,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-size * 0.7, 0)
        ..lineTo(0, 0)
        ..lineTo(0, size * 1.1)
        ..close(),
      Paint()..color = d,
    );
    final Paint tail = Paint()
      ..color = const Color(0xFFFF9EB6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size * 0.1
      ..strokeCap = StrokeCap.round;
    final double sway = wave(4) * size * 0.2;
    canvas.drawPath(
      Path()
        ..moveTo(0, size * 1.1)
        ..quadraticBezierTo(sway - size * 0.3, size * 1.5, sway, size * 1.8)
        ..quadraticBezierTo(
          sway + size * 0.3,
          size * 2.1,
          sway * 0.5,
          size * 2.4,
        ),
      tail,
    );
    canvas.restore();
  }

  void _string(
    Canvas canvas,
    Offset from,
    Offset to, {
    double wiggle = 0,
    double width = 2,
  }) {
    final Path path = Path()..moveTo(from.dx, from.dy);
    const int steps = 24;
    for (int i = 1; i <= steps; i++) {
      final double t = i / steps;
      final Offset p = Offset.lerp(from, to, t)!;
      final double off =
          math.sin(t * math.pi * 6) * wiggle * math.sin(t * math.pi);
      path.lineTo(p.dx + off * 0.4, p.dy + off);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF8B6B4E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _efeKite(Canvas canvas, double w, double h, Offset hand, bool free) {
    if (free) {
      final double g = Curves.easeOut.transform(
        state.scene == 'efeFree' ? grow('efeFree') : 1,
      );
      final Offset stuck = Offset(w * 0.72, h * 0.32);
      final Offset flying = Offset(w * 0.34, h * 0.16 + wave(2) * h * 0.01);
      final Offset kite = Offset.lerp(stuck, flying, g)!;
      _string(canvas, hand, kite, width: 1.6);
      _kite(canvas, kite, h * 0.07, 0.25 + wave(2) * 0.05);
      return;
    }
    final int done = _knotIds.where(has).length;
    final Offset kite = Offset(w * 0.72, h * 0.32);
    final double wiggle = h * 0.05 * (1 - done / 3);
    _string(canvas, hand, kite, wiggle: wiggle, width: 2);
    _kite(canvas, kite, h * 0.07, 0.6);
    if (state.scene == 'efeString') {
      for (int i = 0; i < 3; i++) {
        if (has(_knotIds[i])) continue;
        final Offset p = Offset.lerp(hand, kite, 0.22 + 0.26 * i)!;
        final bool next = state.dock?.hintOption == _knotIds[i] || (i == done);
        final double pulse = next && moving ? 0.6 + 0.4 * wave(6) : 0.7;
        canvas.drawCircle(
          p,
          h * 0.05,
          Paint()
            ..color = const Color(0xFFFFF3C4).withValues(alpha: 0.7 * pulse),
        );
        canvas.drawCircle(
          p,
          h * 0.02,
          Paint()..color = const Color(0xFF8B6B4E),
        );
      }
    }
  }

  void _minaKite(Canvas canvas, double w, double h, bool free) {
    if (!free) {
      _kite(
        canvas,
        Offset(w * 0.56, h * 0.9),
        h * 0.06,
        1.2,
        a: const Color(0xFFFFE08A),
        b: const Color(0xFFFFB2C6),
        d: const Color(0xFFB8E0F5),
      );
      if (state.scene == 'minaKite') {
        final double pulse = moving ? 0.6 + 0.4 * wave(6) : 0.7;
        canvas.drawCircle(
          Offset(w * 0.56, h * 0.9),
          h * 0.09,
          Paint()
            ..color = const Color(0xFFFFF3C4).withValues(alpha: 0.5 * pulse),
        );
      }
    } else {
      final double g = state.scene == 'minaFree'
          ? Curves.easeOut.transform(grow('minaFree'))
          : 1;
      final Offset ground = Offset(w * 0.56, h * 0.9);
      final Offset held = Offset(w * 0.8, h * 0.52);
      _kite(
        canvas,
        Offset.lerp(ground, held, g)!,
        h * 0.06,
        1.2 - 1.0 * g,
        a: const Color(0xFFFFE08A),
        b: const Color(0xFFFFB2C6),
        d: const Color(0xFFB8E0F5),
      );
    }
  }

  void _flying(
    Canvas canvas,
    double w,
    double h,
    Offset efeHand,
    Offset minaHand,
  ) {
    final bool turns = state.scene == 'turns';
    final bool efeTurn = wave(2) >= 0;
    final Offset efeKite = Offset(
      w * 0.32,
      turns && !efeTurn ? h * 0.36 : h * 0.14 + wave(2) * h * 0.015,
    );
    final Offset minaKite = Offset(
      w * 0.68,
      turns && efeTurn ? h * 0.36 : h * 0.2 + wave(2, 0.3) * h * 0.015,
    );
    _string(canvas, efeHand, efeKite, width: 1.6);
    _string(canvas, minaHand, minaKite, width: 1.6);
    _kite(canvas, efeKite, h * 0.07, 0.2 + wave(2) * 0.05);
    _kite(
      canvas,
      minaKite,
      h * 0.07,
      -0.2 + wave(2) * 0.05,
      a: const Color(0xFFFFE08A),
      b: const Color(0xFFFFB2C6),
      d: const Color(0xFFB8E0F5),
    );
  }

  void _together(
    Canvas canvas,
    double w,
    double h,
    Offset efeHand,
    Offset minaHand,
  ) {
    final Offset kite = Offset(w * 0.5, h * 0.12 + wave(2) * h * 0.012);
    _string(canvas, efeHand, kite, width: 1.6);
    _string(canvas, minaHand, kite, width: 1.6);
    _kite(canvas, kite, h * 0.1, wave(2) * 0.05);
  }

  void _hearts(Canvas canvas, double w, double h) {
    for (int i = 0; i < 3; i++) {
      final double t = moving ? (cycle * 3 + i / 3) % 1 : i / 3;
      paintHeart(
        canvas,
        Offset(w * (0.42 + 0.08 * i), h * (0.5 - 0.22 * t)),
        h * 0.025,
        const Color(0xFFFF9EB6).withValues(alpha: 1 - t),
      );
    }
  }
}
