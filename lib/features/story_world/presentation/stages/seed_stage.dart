import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../../../world_map/presentation/painting/nature_motifs.dart';
import 'stage_common.dart';

/// "Küçük Tohumun Yolculuğu": Lila finds a seed, the child helps it find a
/// home, water and sun, and Blue Butterfly picks a flower.
///
/// The picture is drawn from the scene name and the milestones the story has
/// reached (`settled`, `rain`, `sprout`, `sun`, `bud`, `bloom`), so it also
/// works when a film clip is not bundled.
class SeedStagePainter extends StagePainter {
  const SeedStagePainter({
    required super.state,
    required super.cycle,
    required super.moving,
    required super.grow,
  });

  static const Color _pink = Color(0xFFFFB2C6);
  static const Color _yellow = Color(0xFFFFD98A);
  static const Color _stem = Color(0xFF6FBF73);
  static const Color _leafGreen = Color(0xFF8CD48F);
  static const Color _butterflyWing = Color(0xFF7DB5F2);
  static const Color _butterflyAccent = Color(0xFFB9D8FA);
  static const Color _ink = Color(0xFF5B4B72);

  static const List<String> _cloudScenes = <String>[
    'needWater',
    'cloudSurprised',
    'raining',
    'sprout',
    'songRain',
  ];
  static const List<String> _rainScenes = <String>['raining', 'songRain'];
  static const List<String> _bigSunScenes = <String>[
    'cloudsPart',
    'sunAsk',
    'sunGlow',
    'songSun',
  ];
  static const List<String> _flowerScenes = <String>[
    'twoFlowers',
    'butterflyLands',
    'songButterfly',
    'closing',
  ];

  /// The size of the still and of the film under this painter (Lila kneeling
  /// by the seed in the soil). Only what the child's touches bring to life and
  /// the film does not show is drawn here, over it.
  static const Size photo = Size(720, 1280);

  /// Where the soil is, as a fraction of the picture's height.
  static const double _soilY = 0.79;

  /// Whether the film already shows this scene's cloud, rain and sun. The
  /// song's small movements are always drawn.
  bool get _filmCovers => state.filmShown && !state.scene.startsWith('song');

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = math.max(
      size.width / photo.width,
      size.height / photo.height,
    );
    final Size shown = Size(photo.width * scale, photo.height * scale);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final double w = shown.width;
    final double h = w * 1.2;
    // The picture is cropped to the screen; these are its visible edges.
    final double cropTop = (shown.height - size.height) / 2;

    // Sky layer: anchored to the top of the screen.
    canvas.save();
    canvas.translate((size.width - w) / 2, size.height * 0.03);
    if (_sunShown && !_filmCovers) _sun(canvas, w, h);
    if (inScene(_cloudScenes) && !_filmCovers) _rainCloud(canvas, w, h);
    if (inScene(const <String>['cloudsPart']) && !_filmCovers) {
      _partingClouds(canvas, w, h);
    }
    if (state.scene == 'closing') _bird(canvas, w, h);
    canvas.restore();

    // Rain falls from the cloud down to the soil.
    if (inScene(_rainScenes) && !_filmCovers) {
      _rain(
        canvas,
        w,
        size.height * 0.03 + w * 0.2,
        shown.height * _soilY - cropTop,
      );
    }

    // Ground layer: anchored to the soil of the picture.
    canvas.save();
    canvas.translate(
      (size.width - w) / 2,
      shown.height * _soilY - cropTop - h * 0.86,
    );
    if (inScene(const <String>['chooseHome'])) _soilGlow(canvas, w, h);
    if (inScene(const <String>['sunGlow'])) _goldenGlow(canvas, w, h);
    if (inScene(_flowerScenes)) {
      _flowers(canvas, w, h);
    } else {
      _plantAt(canvas, w, h);
    }
    if (_butterflyShown) _butterfly(canvas, w, h);
    if (state.scene == 'butterflyLands') _joy(canvas, w, h);
    if (state.scene == 'closing') _dew(canvas, w, h);
    canvas.restore();
    canvas.restore();
  }

  // ------------------------------------------------------------- growth

  /// How far the plant has grown: 0 nothing, 1 seed in the soil, 2 sprout,
  /// 3 tall sprout, 4 bud, 5 open flower.
  double get _growth {
    switch (state.scene) {
      case 'songSeed' || 'songRain':
        return 1;
      case 'songSun':
        return 2 + Curves.easeInOut.transform(grow('songSun'));
      case 'songBloom':
        return 4 + Curves.easeInOut.transform(grow('songBloom'));
    }
    double p = 0;
    if (has('settled')) p = 1;
    if (has('sprout')) p = 1 + Curves.easeOut.transform(grow('sprout'));
    if (has('sun')) p = 2 + Curves.easeInOut.transform(grow('sun'));
    if (has('bud')) p = 3 + Curves.easeInOut.transform(grow('bud'));
    if (has('bloom')) p = 4 + Curves.easeInOut.transform(grow('bloom'));
    return p;
  }

  // ---------------------------------------------------------------- sky

  bool get _sunShown =>
      inScene(_bigSunScenes) ||
      has('sun') && !inScene(const <String>['songSeed', 'songRain']);

  void _sun(Canvas canvas, double w, double h) {
    final bool big = inScene(_bigSunScenes);
    final double rise = inScene(const <String>['cloudsPart'])
        ? Curves.easeOut.transform(grow('cloudsPart'))
        : 1;
    final Offset c = big
        ? Offset(w * 0.5, h * (0.34 - 0.14 * rise))
        : Offset(w * 0.84, h * 0.13);
    final double r = big ? h * 0.115 : h * 0.06;
    final double pulse = moving ? 1 + 0.03 * wave(4) : 1;
    canvas.drawCircle(
      c,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF3C4).withValues(alpha: 0.85 * rise),
            const Color(0x00FFF3C4),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.6)),
    );
    final Paint ray = Paint()
      ..color = const Color(0xFFFFD36B).withValues(alpha: 0.85 * rise)
      ..strokeWidth = r * 0.16
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double a =
          i * math.pi / 6 + (moving ? cycle * 2 * math.pi : 0) * 0.1;
      final Offset dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * r * 1.3, c + dir * r * 1.7 * pulse, ray);
    }
    canvas.drawCircle(
      c,
      r * pulse,
      Paint()..color = const Color(0xFFFFE08A).withValues(alpha: rise),
    );
    if (big) _smile(canvas, c, r);
  }

  /// A warm face: two eyes, rosy cheeks and a wide smile.
  void _smile(Canvas canvas, Offset c, double r) {
    final Paint ink = Paint()..color = _ink;
    canvas.drawCircle(c + Offset(-r * 0.36, -r * 0.1), r * 0.09, ink);
    canvas.drawCircle(c + Offset(r * 0.36, -r * 0.1), r * 0.09, ink);
    final Paint cheek = Paint()
      ..color = const Color(0xFFFF9EB0).withValues(alpha: 0.5);
    canvas.drawCircle(c + Offset(-r * 0.55, r * 0.2), r * 0.15, cheek);
    canvas.drawCircle(c + Offset(r * 0.55, r * 0.2), r * 0.15, cheek);
    canvas.drawArc(
      Rect.fromCenter(
        center: c + Offset(0, r * 0.2),
        width: r * 0.8,
        height: r * 0.5,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..strokeCap = StrokeCap.round,
    );
  }

  void _cloudBody(Canvas canvas, Offset c, double s, {double alpha = 1}) {
    final Paint shade = Paint()
      ..color = const Color(0xFFDCD6F0).withValues(alpha: alpha);
    final Paint white = Paint()
      ..color = const Color(0xFFF8F5FF).withValues(alpha: alpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(0, s * 0.1),
        width: s * 0.84,
        height: s * 0.32,
      ),
      shade,
    );
    canvas.drawCircle(c + Offset(-s * 0.26, s * 0.02), s * 0.17, white);
    canvas.drawCircle(c + Offset(s * 0.27, s * 0.02), s * 0.18, white);
    canvas.drawCircle(c + Offset(0, -s * 0.08), s * 0.25, white);
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(0, s * 0.05),
        width: s * 0.8,
        height: s * 0.28,
      ),
      white,
    );
  }

  /// The chubby rain cloud: it looks surprised when the child touches it.
  void _rainCloud(Canvas canvas, double w, double h) {
    final double s = w * 0.42;
    final Offset c = Offset(w * 0.72 + wave(3) * w * 0.01, h * 0.1);
    _cloudBody(canvas, c, s);
    final bool surprised = inScene(const <String>['cloudSurprised']);
    final Paint ink = Paint()..color = _ink;
    for (final double side in <double>[-1, 1]) {
      final Offset eye = c + Offset(side * s * 0.1, s * 0.03);
      if (surprised) {
        canvas.drawCircle(
          eye,
          s * 0.05,
          Paint()..color = const Color(0xFFFFFFFF),
        );
        canvas.drawCircle(eye, s * 0.05, ink..style = PaintingStyle.stroke);
        ink.style = PaintingStyle.fill;
        canvas.drawCircle(eye, s * 0.022, ink);
      } else {
        canvas.drawCircle(eye, s * 0.03, ink);
      }
      canvas.drawCircle(
        c + Offset(side * s * 0.2, s * 0.1),
        s * 0.045,
        Paint()..color = const Color(0xFFFF9EB0).withValues(alpha: 0.45),
      );
    }
    if (surprised) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(0, s * 0.12),
          width: s * 0.06,
          height: s * 0.08,
        ),
        ink,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: c + Offset(0, s * 0.09),
          width: s * 0.14,
          height: s * 0.08,
        ),
        0.2,
        math.pi - 0.4,
        false,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.014
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// The clouds drift apart and the sun shows itself.
  void _partingClouds(Canvas canvas, double w, double h) {
    final double t = Curves.easeInOut.transform(grow('cloudsPart'));
    final double s = w * 0.42;
    _cloudBody(
      canvas,
      Offset(w * (0.42 - 0.34 * t), h * 0.2),
      s,
      alpha: 1 - 0.3 * t,
    );
    _cloudBody(
      canvas,
      Offset(w * (0.58 + 0.34 * t), h * 0.22),
      s,
      alpha: 1 - 0.3 * t,
    );
  }

  /// Soft rain: small drops that fade before they reach the soil.
  void _rain(Canvas canvas, double w, double from, double to) {
    for (int i = 0; i < 9; i++) {
      final double t = moving ? (cycle * 6 + i / 9) % 1 : i / 9;
      final Offset at = Offset(w * (0.74 + 0.02 * i), from + (to - from) * t);
      canvas.drawOval(
        Rect.fromCenter(center: at, width: w * 0.014, height: w * 0.04),
        Paint()
          ..color = const Color(
            0xFF8EC5EE,
          ).withValues(alpha: 0.9 * (1 - t * 0.5)),
      );
    }
  }

  void _goldenGlow(Canvas canvas, double w, double h) {
    final double g = Curves.easeOut.transform(grow('sunGlow'));
    final Offset c = Offset(w * 0.5, h * 0.6);
    final double pulse = moving ? 0.85 + 0.15 * wave(4) : 1;
    canvas.drawCircle(
      c,
      w * 0.55,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFD36B).withValues(alpha: 0.6 * g * pulse),
            const Color(0x00FFD36B),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: w * 0.55)),
    );
  }

  // --------------------------------------------------- home and the plant

  /// Where the seed grows: on the soil at the right of the picture, clear of
  /// Lila's face.
  Offset get _base => const Offset(0.58, 0.86);

  /// The soil glows softly when Lila points out the soft soil.
  void _soilGlow(Canvas canvas, double w, double h) {
    if (state.dock?.hintOption == null) return;
    final Offset at = Offset(w * 0.5, h * 0.86);
    final double pulse = moving ? 0.6 + 0.4 * wave(4) : 0.8;
    canvas.drawOval(
      Rect.fromCenter(center: at, width: w * 0.9, height: h * 0.16),
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                const Color(0xFFFFF0B0).withValues(alpha: 0.75 * pulse),
                const Color(0x00FFF0B0),
              ],
            ).createShader(
              Rect.fromCenter(center: at, width: w * 0.9, height: h * 0.16),
            ),
    );
  }

  void _glow(Canvas canvas, Offset at, double w, bool on) {
    if (!on) return;
    final double pulse = moving ? 0.6 + 0.4 * wave(4) : 0.8;
    canvas.drawCircle(
      at,
      w * 0.17,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFFFF0B0).withValues(alpha: 0.85 * pulse),
            const Color(0x00FFF0B0),
          ],
        ).createShader(Rect.fromCircle(center: at, radius: w * 0.17)),
    );
  }

  void _plantAt(Canvas canvas, double w, double h) {
    final double p = _growth;
    // The film shows the seed and its first sprout itself.
    if (p <= 1.02 || (state.filmShown && p < 2)) return;
    _plant(
      canvas,
      Offset(w * _base.dx, h * _base.dy),
      w,
      h,
      p,
      pink: true,
      fromFilm: state.filmShown,
    );
  }

  void _plant(
    Canvas canvas,
    Offset base,
    double w,
    double h,
    double p, {
    required bool pink,
    double petalsOpen = 1,
    bool fromFilm = false,
  }) {
    // After the film the sprout is tiny; it grows on from there.
    final double up = fromFilm
        ? (p <= 3 ? 0.03 + 0.25 * (p - 2) : 0.28)
        : p <= 2
        ? 0.16 * (p - 1)
        : p <= 3
        ? 0.16 + 0.12 * (p - 2)
        : 0.28;
    const double lean = 0;
    final Offset top = base + Offset(lean, -h * up);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(base.dx, (base.dy + top.dy) / 2, top.dx, top.dy),
      Paint()
        ..color = _stem
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02
        ..strokeCap = StrokeCap.round,
    );
    final double leafSize = math.min(1.0, (p - 1) * 1.4).clamp(0.0, 1.0);
    final Paint leaf = Paint()..color = _leafGreen;
    for (final double side in <double>[-1, 1]) {
      canvas.save();
      canvas.translate(
        (base.dx + top.dx) / 2,
        base.dy - (base.dy - top.dy) * 0.55,
      );
      canvas.rotate(side * 0.9);
      canvas.drawOval(
        Rect.fromLTWH(
          -w * 0.03,
          -h * 0.07 * leafSize,
          w * 0.06,
          h * 0.07 * leafSize,
        ),
        leaf,
      );
      canvas.restore();
    }
    if (p > 3) {
      final double budG = math.min(1.0, p - 3);
      final double open = math.max(0.0, p - 4);
      if (open < 1) {
        canvas.drawOval(
          Rect.fromCenter(
            center: top,
            width: w * 0.08 * budG,
            height: h * 0.075 * budG,
          ),
          Paint()..color = const Color(0xFF86CC86),
        );
      }
      if (open > 0) {
        paintFlowerHead(
          canvas,
          top,
          w * 0.1 * Curves.easeOut.transform(open),
          pink ? _pink : _yellow,
          open: petalsOpen,
        );
      }
    }
  }

  // ---------------------------------------------------- the two flowers

  void _flowers(Canvas canvas, double w, double h) {
    const double pinkX = 0.64;
    const double yellowX = 0.87;
    final String? chosen = state.choices['flower'];
    const double sway = 0;
    for (final (double x, bool pink, double height) in <(double, bool, double)>[
      (pinkX, true, 0.3),
      (yellowX, false, 0.27),
    ]) {
      final Offset base = Offset(w * x, h * 0.82);
      final Offset head = base + Offset(sway * w * 0.006, -h * height);
      canvas.drawPath(
        Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(
            base.dx,
            (base.dy + head.dy) / 2,
            head.dx,
            head.dy,
          ),
        Paint()
          ..color = _stem
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            base.dx + w * 0.05,
            (base.dy + head.dy) / 2 + h * 0.03,
          ),
          width: w * 0.09,
          height: h * 0.035,
        ),
        Paint()..color = _leafGreen,
      );
      if (state.scene == 'butterflyLands' && (chosen == 'pink') == pink) {
        _glow(canvas, head, w * 0.8, true);
      }
      paintFlowerHead(canvas, head, w * 0.1, pink ? _pink : _yellow);
    }
    if (state.scene == 'closing') {
      // Other flowers of the meadow.
      for (final (double, Color) small in <(double, Color)>[
        (0.5, const Color(0xFFCDB8F5)),
        (0.9, _pink),
        (0.16, _yellow),
      ]) {
        final Offset base = Offset(w * small.$1, h * 0.86);
        final Offset head =
            base + Offset(wave(3, small.$1) * w * 0.006, -h * 0.13);
        canvas.drawLine(
          base,
          head,
          Paint()
            ..color = _stem
            ..strokeWidth = w * 0.012
            ..strokeCap = StrokeCap.round,
        );
        paintFlowerHead(canvas, head, w * 0.045, small.$2);
      }
    }
  }

  // ------------------------------------------------------- the butterfly

  bool get _butterflyShown => inScene(const <String>[
    'butterflyArrives',
    'twoFlowers',
    'butterflyLands',
    'songButterfly',
    'closing',
  ]);

  Offset _flowerHeadAt(bool pink, double w, double h) =>
      Offset(w * (pink ? 0.64 : 0.87), h * (0.82 - (pink ? 0.3 : 0.27)));

  /// Blue Butterfly circles, slows, and lands on the flower the child chose.
  void _butterfly(Canvas canvas, double w, double h) {
    late Offset at;
    late double flap;
    double angle = wave(2) * 0.2;
    switch (state.scene) {
      case 'butterflyArrives':
        final double calm = Curves.easeIn.transform(grow('butterflyArrives'));
        final double r = w * (0.26 - 0.1 * calm);
        final double a = moving ? cycle * 2 * math.pi * 2 : 0;
        at = Offset(
          w * 0.5 + math.cos(a) * r,
          h * 0.42 + math.sin(a) * r * 0.5,
        );
        flap = _quickFlap(20 - 12 * calm);
      case 'twoFlowers':
        at = Offset(w * 0.5 + wave(2) * w * 0.04, h * 0.3 + wave(3) * h * 0.02);
        flap = _quickFlap(6);
      case 'butterflyLands':
        final bool pink = state.choices['flower'] != 'yellow';
        final Offset target = _flowerHeadAt(pink, w, h) + Offset(0, -h * 0.06);
        final double land = Curves.easeInOut.transform(grow('butterflyLands'));
        at = Offset.lerp(Offset(w * 0.5, h * 0.3), target, land)!;
        flap = _quickFlap(4 + 4 * (1 - land));
        angle = 0;
      default:
        final bool pink = state.choices['flower'] != 'yellow';
        at = _flowerHeadAt(pink, w, h) + Offset(0, -h * 0.06);
        // Resting: the wings open and close very slowly.
        flap = moving
            ? 0.55 + 0.45 * math.sin(2 * math.pi * cycle * 2).abs()
            : 0.8;
        angle = 0;
    }
    drawButterfly(
      canvas,
      at,
      h * 0.12,
      flap: flap,
      wing: _butterflyWing,
      wingAccent: _butterflyAccent,
      angle: angle,
    );
  }

  double _quickFlap(double speed) => moving
      ? 0.4 +
            0.6 *
                math.sin(2 * math.pi * cycle * speed.round().clamp(1, 40)).abs()
      : 0.8;

  // ---------------------------------------------------------- the closing

  void _bird(Canvas canvas, double w, double h) {
    final double t = moving ? cycle * 2 % 1 : 0.3;
    drawGlidingBird(
      canvas,
      Offset(
        w * (0.1 + 0.8 * t),
        h * 0.13 + math.sin(t * 2 * math.pi) * h * 0.015,
      ),
      h * 0.035,
      flap: wave(30),
      color: const Color(0xFF8593BD),
    );
  }

  /// Small stars and hearts rise from the chosen flower when the butterfly
  /// lands: a quiet cheer, drawn slowly and without flicker.
  void _joy(Canvas canvas, double w, double h) {
    final double land = grow('butterflyLands');
    if (land < 0.6) return;
    final bool pink = state.choices['flower'] != 'yellow';
    final Offset from = _flowerHeadAt(pink, w, h);
    const List<Color> colors = <Color>[
      Color(0xFFFFB2C6),
      Color(0xFFFFD98A),
      Color(0xFFCDB8F5),
    ];
    for (int i = 0; i < 9; i++) {
      final double t = moving ? (cycle * 3 + i / 9) % 1 : i / 9;
      final double side = (i.isEven ? 1 : -1) * (0.2 + 0.1 * (i % 3));
      final Offset at = from + Offset(side * w * 0.5 * t, -h * 0.3 * t);
      final double fade = math.sin(math.pi * t);
      final Color c = colors[i % 3].withValues(alpha: 0.9 * fade);
      if (i % 3 == 0) {
        paintHeart(canvas, at, w * 0.022, c);
      } else {
        paintStar(canvas, at, w * 0.026, c);
      }
    }
  }

  /// A dew drop shining on the chosen flower.
  void _dew(Canvas canvas, double w, double h) {
    final bool pink = state.choices['flower'] != 'yellow';
    final Offset dew = _flowerHeadAt(pink, w, h) + Offset(w * 0.07, h * 0.03);
    final double shine = moving ? 0.6 + 0.4 * wave(3) : 0.8;
    canvas.drawOval(
      Rect.fromCenter(center: dew, width: w * 0.022, height: h * 0.032),
      Paint()..color = const Color(0xFFCFEBFF),
    );
    paintStar(
      canvas,
      dew + Offset(w * 0.014, -h * 0.014),
      w * 0.014 * shine,
      const Color(0xFFFFFFFF),
    );
  }
}
