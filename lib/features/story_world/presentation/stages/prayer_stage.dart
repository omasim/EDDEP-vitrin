import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'stage_common.dart';

/// "Lila Namaz Kılıyor": a quiet garden at night. In this picture Lila and
/// Mina wear full prayer dress: the headscarf covers all of their hair and
/// their sleeves and dresses are long.
///
/// The prayer itself is shown calmly: it is not a game, is never scored and
/// the child is not asked to copy it. Its movements still have to be reviewed
/// by a qualified person before release.
class PrayerStagePainter extends StagePainter {
  const PrayerStagePainter({
    required super.state,
    required super.cycle,
    required super.moving,
    required super.grow,
  });

  static const Color _lilaScarf = Color(0xFFC9B3EA);
  static const Color _lilaDress = Color(0xFFB39BD8);
  static const Color _minaScarf = Color(0xFFFFE08A);
  static const Color _minaDress = Color(0xFFF6D28B);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final bool starsView = state.scene == 'starsView';
    paintSky(
      canvas,
      size,
      const <Color>[
        Color(0xFF2E3577),
        Color(0xFF5F55A6),
        Color(0xFFB98BB4),
        Color(0xFFF0C4A8),
      ],
      const <double>[0, 0.4, 0.66, 0.84],
    );
    _stars(canvas, w, h, starsView);
    _moon(canvas, w, h, starsView);
    paintHill(canvas, size, h * 0.68, h * 0.02, const Color(0xFF4E4B94), 1);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.76, w, h * 0.24),
      Paint()..color = const Color(0xFF3F5A52),
    );
    final double glow = moving ? 0.75 + 0.25 * wave(3) : 0.85;
    paintLantern(
      canvas,
      Offset(w * 0.08, h * 0.56),
      h * 0.2,
      glow,
      groundY: h * 0.88,
    );
    paintLantern(
      canvas,
      Offset(w * 0.93, h * 0.6),
      h * 0.18,
      glow,
      groundY: h * 0.88,
    );

    if (starsView) {
      // The child looks up at the sky; Lila prays far away, small and calm.
      _mat(canvas, Offset(w * 0.5, h * 0.93), w * 0.14, h * 0.035);
      paintCoveredChild(
        canvas,
        Offset(w * 0.5, h * 0.93),
        h * 0.2,
        scarf: _lilaScarf,
        dress: _lilaDress,
        eyesClosed: true,
        handsFolded: true,
      );
      return;
    }
    if (state.scene == 'mat') {
      _mat(canvas, Offset(w * 0.74, h * 0.9), w * 0.34, h * 0.08);
      paintCoveredChild(
        canvas,
        Offset(w * 0.17, h * 0.95),
        h * 0.46,
        scarf: _lilaScarf,
        dress: _lilaDress,
      );
      paintCoveredChild(
        canvas,
        Offset(w * 0.41, h * 0.95),
        h * 0.42,
        scarf: _minaScarf,
        dress: _minaDress,
      );
      return;
    }
    // 'praying' and 'end'
    final Offset lilaFeet = Offset(w * 0.44, h * 0.95);
    canvas.drawCircle(
      lilaFeet + Offset(0, -h * 0.28),
      h * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                const Color(0xFFFFE3A0).withValues(alpha: 0.28),
                const Color(0x00FFE3A0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: lilaFeet + Offset(0, -h * 0.28),
                radius: h * 0.42,
              ),
            ),
    );
    _mat(
      canvas,
      Offset(w * 0.44, h * 0.94),
      w * 0.34,
      h * 0.09,
      starry: state.scene == 'end',
    );
    paintCoveredChild(
      canvas,
      lilaFeet,
      h * 0.6,
      scarf: _lilaScarf,
      dress: _lilaDress,
      eyesClosed: true,
      handsFolded: true,
    );
    paintCoveredChild(
      canvas,
      Offset(w * 0.82, h * 0.96),
      h * 0.36,
      scarf: _minaScarf,
      dress: _minaDress,
      eyesClosed: true,
      handsFolded: true,
    );
  }

  void _stars(Canvas canvas, double w, double h, bool big) {
    final math.Random random = math.Random(6);
    final int count = big ? 60 : 32;
    for (int i = 0; i < count; i++) {
      final double twinkle = moving
          ? 0.5 + 0.5 * wave(2 + i % 3, i * 0.11)
          : 0.8;
      final Offset c = Offset(
        random.nextDouble() * w,
        random.nextDouble() * h * (big ? 0.75 : 0.55),
      );
      final double r =
          h *
          (big
              ? 0.006 + 0.01 * random.nextDouble()
              : 0.003 + 0.004 * random.nextDouble());
      if (big && i % 5 == 0) {
        paintStar(
          canvas,
          c,
          r * 2.2,
          const Color(0xFFFFF1B0).withValues(alpha: 0.5 + 0.5 * twinkle),
        );
      } else {
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = const Color(
              0xFFFFF6D6,
            ).withValues(alpha: 0.4 + 0.6 * twinkle),
        );
      }
    }
  }

  void _moon(Canvas canvas, double w, double h, bool big) {
    final double r = h * (big ? 0.14 : 0.09);
    final Offset c = Offset(w * 0.78, h * (big ? 0.22 : 0.17));
    canvas.drawCircle(
      c,
      r * 1.9,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF1C2).withValues(alpha: 0.45),
            const Color(0x00FFF1C2),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.9)),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: r)),
        Path()..addOval(
          Rect.fromCircle(
            center: c + Offset(r * 0.45, -r * 0.22),
            radius: r * 0.9,
          ),
        ),
      ),
      Paint()..color = const Color(0xFFFFF1C2),
    );
  }

  void _mat(
    Canvas canvas,
    Offset centre,
    double width,
    double height, {
    bool starry = false,
  }) {
    final Rect mat = Rect.fromCenter(
      center: centre,
      width: width,
      height: height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(mat, Radius.circular(height * 0.1)),
      Paint()..color = const Color(0xFF3F8F8F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        mat.deflate(height * 0.14),
        Radius.circular(height * 0.06),
      ),
      Paint()
        ..color = const Color(0xFFFFE08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, height * 0.04),
    );
    if (starry) {
      for (int i = 0; i < 5; i++) {
        paintStar(
          canvas,
          Offset(mat.left + mat.width * (0.15 + 0.175 * i), mat.center.dy),
          height * 0.13,
          const Color(0xFFFFE08A),
        );
      }
    }
  }
}
