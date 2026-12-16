import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../domain/story_world.dart';
import 'stage_common.dart';

/// "Ezanı Dinleyelim": Lila and Mina in the lantern garden hear the call to
/// prayer, then make a peaceful prayer corner.
class EzanStagePainter extends StagePainter {
  const EzanStagePainter({
    required super.state,
    required super.cycle,
    required super.moving,
    required super.grow,
  });

  bool get _corner => state.scene.startsWith('corner') || state.scene == 'end';

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    paintSky(
      canvas,
      size,
      const <Color>[
        Color(0xFF343A82),
        Color(0xFF6C5FAE),
        Color(0xFFC99AB8),
        Color(0xFFF3C7A8),
      ],
      const <double>[0, 0.4, 0.65, 0.82],
    );
    _stars(canvas, w, h);
    _moon(canvas, w, h);
    _skyline(canvas, w, h);
    if (state.scene == 'listening') {
      _rings(canvas, w, h);
    }
    paintHill(canvas, size, h * 0.66, h * 0.02, const Color(0xFF4E4B94), 1);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.74, w, h * 0.26),
      Paint()..color = const Color(0xFF3F5A52),
    );
    _flowers(canvas, w, h);

    final double glow = moving ? 0.75 + 0.25 * wave(3) : 0.85;
    paintLantern(
      canvas,
      Offset(w * 0.08, h * 0.56),
      h * 0.2,
      glow,
      groundY: h * 0.86,
    );
    paintLantern(
      canvas,
      Offset(w * 0.93, h * 0.6),
      h * 0.18,
      glow,
      groundY: h * 0.86,
    );

    if (_corner) {
      _cornerScene(canvas, w, h);
    } else {
      final double sway = state.scene == 'lanternGarden'
          ? wave(2) * w * 0.012
          : 0;
      paintCharacter(
        canvas,
        Speaker.lila,
        Offset(w * 0.34 + sway, h * 0.95),
        h * 0.5,
      );
      paintCharacter(
        canvas,
        Speaker.mina,
        Offset(w * 0.66 + sway, h * 0.95),
        h * 0.46,
      );
    }
  }

  void _stars(Canvas canvas, double w, double h) {
    final math.Random random = math.Random(3);
    final double calm = state.silent ? 1.0 : 0.85;
    for (int i = 0; i < 34; i++) {
      final double twinkle = moving
          ? 0.5 + 0.5 * wave(2 + i % 3, i * 0.13)
          : 0.8;
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h * 0.55),
        h * (0.003 + 0.004 * random.nextDouble()),
        Paint()
          ..color = const Color(
            0xFFFFF6D6,
          ).withValues(alpha: (0.4 + 0.6 * twinkle) * calm),
      );
    }
  }

  void _moon(Canvas canvas, double w, double h) {
    final Offset c = Offset(w * 0.8, h * 0.16);
    canvas.drawCircle(
      c,
      h * 0.16,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF1C2).withValues(alpha: 0.5),
            const Color(0x00FFF1C2),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: h * 0.16)),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: h * 0.09)),
        Path()..addOval(
          Rect.fromCircle(
            center: c + Offset(h * 0.04, -h * 0.02),
            radius: h * 0.08,
          ),
        ),
      ),
      Paint()..color = const Color(0xFFFFF1C2),
    );
  }

  void _skyline(Canvas canvas, double w, double h) {
    final Paint silhouette = Paint()..color = const Color(0xFF4A4790);
    final Offset dome = Offset(w * 0.6, h * 0.56);
    canvas.drawCircle(
      dome,
      h * 0.2,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD9A0).withValues(alpha: 0.35),
            const Color(0x00FFD9A0),
          ],
        ).createShader(Rect.fromCircle(center: dome, radius: h * 0.2)),
    );
    canvas.drawRect(
      Rect.fromLTRB(w * 0.44, h * 0.56, w * 0.76, h * 0.68),
      silhouette,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.6, h * 0.56),
        width: w * 0.2,
        height: h * 0.2,
      ),
      math.pi,
      math.pi,
      true,
      silhouette,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.58),
        width: w * 0.1,
        height: h * 0.1,
      ),
      math.pi,
      math.pi,
      true,
      silhouette,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.7, h * 0.58),
        width: w * 0.1,
        height: h * 0.1,
      ),
      math.pi,
      math.pi,
      true,
      silhouette,
    );
    for (final double x in <double>[0.4, 0.8]) {
      canvas.drawRect(
        Rect.fromLTRB(w * (x - 0.012), h * 0.36, w * (x + 0.012), h * 0.68),
        silhouette,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * (x - 0.018), h * 0.36)
          ..lineTo(w * x, h * 0.3)
          ..lineTo(w * (x + 0.018), h * 0.36)
          ..close(),
        silhouette,
      );
    }
    final Paint window = Paint()
      ..color = const Color(0xFFFFD98A).withValues(alpha: 0.9);
    for (int i = 0; i < 6; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * (0.46 + i * 0.05), h * 0.6, w * 0.014, h * 0.035),
        window,
      );
    }
  }

  void _rings(Canvas canvas, double w, double h) {
    for (int i = 0; i < 3; i++) {
      final double t = moving ? (cycle * 3 + i / 3) % 1 : i / 3;
      canvas.drawCircle(
        Offset(w * 0.6, h * 0.56),
        h * (0.12 + 0.28 * t),
        Paint()
          ..color = const Color(0xFFFFE3A0).withValues(alpha: 0.28 * (1 - t))
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.006,
      );
    }
  }

  void _flowers(Canvas canvas, double w, double h) {
    final math.Random random = math.Random(9);
    for (int i = 0; i < 26; i++) {
      final Offset c = Offset(
        random.nextDouble() * w,
        h * (0.78 + random.nextDouble() * 0.2),
      );
      paintFlowerHead(
        canvas,
        c,
        h * (0.012 + 0.01 * random.nextDouble()),
        const <Color>[
          Color(0xFFFFB2C6),
          Color(0xFFCDB8F5),
          Color(0xFFFFFFFF),
          Color(0xFFFFE08A),
        ][random.nextInt(4)],
      );
    }
  }

  void _cornerScene(Canvas canvas, double w, double h) {
    final String scene = state.scene;
    if (scene == 'cornerTree' ||
        (scene == 'end' && state.choices['place'] == 'tree')) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.72, h * 0.32, w * 0.8, h * 0.78),
          Radius.circular(w * 0.02),
        ),
        Paint()..color = const Color(0xFF7A5A48),
      );
      canvas.drawCircle(
        Offset(w * 0.76, h * 0.28),
        w * 0.16,
        Paint()..color = const Color(0xFF4D7A62),
      );
      canvas.drawCircle(
        Offset(w * 0.66, h * 0.36),
        w * 0.09,
        Paint()..color = const Color(0xFF4D7A62),
      );
    } else if (scene == 'cornerFountain' ||
        (scene == 'end' && state.choices['place'] == 'fountain')) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.62, h * 0.66, w * 0.28, h * 0.1),
        Paint()..color = const Color(0xFFD9D2E6),
      );
      canvas.drawRect(
        Rect.fromLTWH(w * 0.74, h * 0.52, w * 0.04, h * 0.16),
        Paint()..color = const Color(0xFFC9C0DC),
      );
      canvas.drawArc(
        Rect.fromLTWH(w * 0.68, h * 0.44, w * 0.16, h * 0.14),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF8EC5EE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.012,
      );
    } else {
      for (int i = 0; i < 6; i++) {
        paintFlowerHead(
          canvas,
          Offset(w * (0.66 + 0.05 * i), h * (0.64 + 0.03 * (i % 2))),
          h * 0.03,
          const <Color>[
            Color(0xFFFFB2C6),
            Color(0xFFCDB8F5),
            Color(0xFFFFE08A),
          ][i % 3],
        );
      }
    }

    paintCharacter(canvas, Speaker.lila, Offset(w * 0.17, h * 0.95), h * 0.5);
    paintCharacter(canvas, Speaker.mina, Offset(w * 0.4, h * 0.95), h * 0.46);

    if (has('mat')) {
      final double g = Curves.easeOut.transform(grow('mat'));
      final Rect mat = Rect.fromCenter(
        center: Offset(w * 0.66, h * 0.88),
        width: w * 0.3 * g,
        height: h * 0.1,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(mat, Radius.circular(h * 0.008)),
        Paint()..color = const Color(0xFF3F8F8F),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          mat.deflate(h * 0.012),
          Radius.circular(h * 0.006),
        ),
        Paint()
          ..color = const Color(0xFFFFE08A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.004,
      );
    }
    if (has('lantern')) {
      final double g = Curves.easeOut.transform(grow('lantern'));
      paintLantern(
        canvas,
        Offset(w * 0.9, h * 0.72),
        h * 0.16 * g,
        moving ? 0.8 + 0.2 * wave(3) : 0.9,
        groundY: h * 0.9,
      );
    }
  }
}
