import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A big, simple picture for a touch target or a map memory. `avatar:<name>`
/// shows a character's portrait; every other key is drawn in pastel shapes.
class StoryIcon extends StatelessWidget {
  const StoryIcon(this.icon, {super.key, required this.size});

  final String icon;
  final double size;

  static const String _avatarPrefix = 'avatar:';

  @override
  Widget build(BuildContext context) {
    if (icon.startsWith(_avatarPrefix)) {
      return ClipOval(
        child: Image.asset(
          'assets/characters/${icon.substring(_avatarPrefix.length)}.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return CustomPaint(
      size: Size.square(size),
      painter: StoryIconPainter(icon),
    );
  }
}

/// Draws the pastel pictograms on a 100 × 100 design grid.
class StoryIconPainter extends CustomPainter {
  const StoryIconPainter(this.icon);

  final String icon;

  static const Color _ink = Color(0xFF5B4B72);
  static const Color _skin = Color(0xFFF6D3B3);
  static const Color _water = Color(0xFF8EC5EE);
  static const Color _leaf = Color(0xFF8CCB8E);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    switch (icon) {
      case 'soil':
        _soil(canvas);
      case 'water':
        _water_(canvas);
      case 'sun':
        _sun(canvas);
      case 'flowerPink':
        _flower(canvas, const Color(0xFFFFB2C6), const Color(0xFFFFD6E0));
      case 'flowerYellow':
        _flower(canvas, const Color(0xFFFFD98A), const Color(0xFFFFEBB8));
      case 'flowerLilac':
        _flower(canvas, const Color(0xFFCDB8F5), const Color(0xFFE6DAF7));
      case 'knot':
        _knot(canvas);
      case 'kite':
        _kite(canvas);
      case 'turns':
        _turns(canvas);
      case 'together':
        _together(canvas);
      case 'blanket':
        _blanket(canvas);
      case 'plates':
        _plates(canvas);
      case 'fruits':
        _fruits(canvas);
      case 'grapes':
        _grapes(canvas);
      case 'placeTree':
        _tree(canvas);
      case 'placeFountain':
        _fountain(canvas);
      case 'placeFlowers':
        _flowerPatch(canvas);
      case 'mat':
        _mat(canvas);
      case 'lantern':
        _lantern(canvas);
      case 'hands':
        _hands(canvas);
      case 'mouthNose':
        _mouthNose(canvas);
      case 'face':
        _face(canvas);
      case 'arms':
        _arms(canvas);
      case 'head':
        _head(canvas);
      case 'feet':
        _feet(canvas);
      case 'watch':
        _eye(canvas);
      case 'stars':
        _stars(canvas);
      case 'basket':
        _basket(canvas);
      case 'drop':
        _drop(canvas);
      case 'ball':
        _beachBall(canvas);
      case 'leaf':
        _bigLeaf(canvas);
      case 'stone':
        _stone(canvas);
      case 'cloud':
        _rainCloud(canvas);
    }
    canvas.restore();
  }

  /// The striped ball of the park game.
  void _beachBall(Canvas canvas) {
    const List<Color> stripes = <Color>[
      Color(0xFFFF9D9D),
      Color(0xFFFFC98A),
      Color(0xFFFFE594),
      Color(0xFFA8DCA0),
      Color(0xFF9CC8F2),
      Color(0xFFCDB8F5),
    ];
    final Rect ball = Rect.fromCircle(center: const Offset(50, 50), radius: 36);
    canvas.save();
    canvas.clipPath(Path()..addOval(ball));
    final double width = ball.width / stripes.length;
    for (int i = 0; i < stripes.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(ball.left + width * i, ball.top, width + 1, ball.height),
        _fill(stripes[i]),
      );
    }
    canvas.restore();
    canvas.drawCircle(ball.center, 36, _stroke(_ink, 3));
  }

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _drops(Canvas canvas, List<Offset> at, [double s = 1]) {
    for (final Offset o in at) {
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 6 * s)
          ..quadraticBezierTo(o.dx + 5 * s, o.dy + 1 * s, o.dx, o.dy + 4 * s)
          ..quadraticBezierTo(o.dx - 5 * s, o.dy + 1 * s, o.dx, o.dy - 6 * s),
        _fill(_water),
      );
    }
  }

  void _bigLeaf(Canvas canvas) {
    final Path leaf = Path()
      ..moveTo(50, 90)
      ..cubicTo(6, 74, 8, 26, 50, 10)
      ..cubicTo(92, 26, 94, 74, 50, 90);
    canvas.drawPath(leaf, _fill(_leaf));
    canvas.drawPath(
      Path()
        ..moveTo(50, 88)
        ..lineTo(50, 24),
      _stroke(const Color(0xFFBFE6BF), 4),
    );
    for (final double y in <double>[40, 56, 70]) {
      canvas.drawLine(
        Offset(50, y),
        Offset(32, y - 10),
        _stroke(const Color(0xFFBFE6BF), 2.5),
      );
      canvas.drawLine(
        Offset(50, y),
        Offset(68, y - 10),
        _stroke(const Color(0xFFBFE6BF), 2.5),
      );
    }
  }

  void _stone(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(12, 78)
        ..cubicTo(6, 50, 26, 26, 52, 28)
        ..cubicTo(80, 28, 96, 52, 88, 78)
        ..quadraticBezierTo(50, 90, 12, 78),
      _fill(const Color(0xFFB8B4C4)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(30, 38, 22, 12),
      _fill(const Color(0xFFD6D3E0)),
    );
  }

  void _rainCloud(Canvas canvas) {
    final Paint white = _fill(const Color(0xFFF4F0FF));
    canvas.drawOval(const Rect.fromLTWH(12, 34, 76, 40), white);
    canvas.drawCircle(const Offset(36, 36), 17, white);
    canvas.drawCircle(const Offset(60, 30), 21, white);
    canvas.drawCircle(const Offset(40, 50), 3, _fill(_ink));
    canvas.drawCircle(const Offset(60, 50), 3, _fill(_ink));
    canvas.drawArc(
      const Rect.fromLTWH(43, 52, 14, 9),
      0.2,
      math.pi - 0.4,
      false,
      _stroke(_ink, 2),
    );
    _drops(canvas, const <Offset>[
      Offset(30, 88),
      Offset(50, 92),
      Offset(70, 88),
    ]);
  }

  void _soil(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(10, 52, 80, 40),
      _fill(const Color(0xFF8B5E3C)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(18, 46, 64, 32),
      _fill(const Color(0xFFA9784F)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(38, 30, 24, 30),
      _fill(const Color(0xFFD9A46E)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 32)
        ..quadraticBezierTo(46, 42, 50, 56),
      _stroke(const Color(0xFFB07A48), 2),
    );
  }

  void _water_(Canvas canvas) {
    final Paint cloud = _fill(const Color(0xFFFFFFFF));
    canvas.drawOval(const Rect.fromLTWH(14, 24, 72, 28), cloud);
    canvas.drawCircle(const Offset(36, 30), 14, cloud);
    canvas.drawCircle(const Offset(56, 26), 17, cloud);
    _drops(canvas, const <Offset>[
      Offset(30, 68),
      Offset(50, 76),
      Offset(70, 68),
    ], 1.4);
  }

  void _sun(Canvas canvas) {
    final Paint ray = _stroke(const Color(0xFFFFD36B), 5);
    for (int i = 0; i < 10; i++) {
      final double a = i * 2 * math.pi / 10;
      canvas.drawLine(
        Offset(50 + math.cos(a) * 30, 50 + math.sin(a) * 30),
        Offset(50 + math.cos(a) * 43, 50 + math.sin(a) * 43),
        ray,
      );
    }
    canvas.drawCircle(const Offset(50, 50), 24, _fill(const Color(0xFFFFE08A)));
    canvas.drawCircle(const Offset(44, 44), 8, _fill(const Color(0xFFFFF2C2)));
  }

  void _flower(Canvas canvas, Color petal, Color inner) {
    canvas.drawLine(
      const Offset(50, 52),
      const Offset(50, 92),
      _stroke(_leaf, 5),
    );
    canvas.drawOval(const Rect.fromLTWH(50, 66, 26, 12), _fill(_leaf));
    canvas.drawOval(const Rect.fromLTWH(24, 72, 26, 12), _fill(_leaf));
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(50, 34);
      canvas.rotate(i * math.pi / 4);
      canvas.drawOval(const Rect.fromLTWH(-8, -26, 16, 26), _fill(petal));
      canvas.drawOval(const Rect.fromLTWH(-4, -22, 8, 16), _fill(inner));
      canvas.restore();
    }
    canvas.drawCircle(const Offset(50, 34), 9, _fill(const Color(0xFFFFD36B)));
  }

  void _knot(Canvas canvas) {
    final Paint rope = _stroke(const Color(0xFFC49A76), 6);
    canvas.drawCircle(const Offset(40, 50), 22, rope);
    canvas.drawCircle(const Offset(60, 50), 22, rope);
    canvas.drawLine(const Offset(2, 76), const Offset(24, 62), rope);
    canvas.drawLine(const Offset(98, 24), const Offset(76, 38), rope);
  }

  void _kite(Canvas canvas) {
    final Path body = Path()
      ..moveTo(50, 8)
      ..lineTo(76, 40)
      ..lineTo(50, 74)
      ..lineTo(24, 40)
      ..close();
    canvas.drawPath(body, _fill(const Color(0xFFFFB2C6)));
    canvas.drawPath(
      Path()
        ..moveTo(50, 8)
        ..lineTo(76, 40)
        ..lineTo(50, 40)
        ..close(),
      _fill(const Color(0xFFB8E0F5)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 40)
        ..lineTo(50, 40)
        ..lineTo(50, 74)
        ..close(),
      _fill(const Color(0xFFFFE08A)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 74)
        ..quadraticBezierTo(38, 84, 50, 90)
        ..quadraticBezierTo(62, 96, 54, 100),
      _stroke(const Color(0xFFFF9EB6), 4),
    );
  }

  void _turns(Canvas canvas) {
    final Paint arrow = _stroke(const Color(0xFF9B86D6), 7);
    canvas.drawArc(const Rect.fromLTWH(16, 16, 68, 68), 0.4, 2.5, false, arrow);
    canvas.drawArc(
      const Rect.fromLTWH(16, 16, 68, 68),
      3.54,
      2.5,
      false,
      arrow,
    );
    final Paint head = _fill(const Color(0xFF9B86D6));
    canvas.drawPath(
      Path()
        ..moveTo(80, 60)
        ..lineTo(92, 42)
        ..lineTo(68, 44)
        ..close(),
      head,
    );
    canvas.drawPath(
      Path()
        ..moveTo(20, 40)
        ..lineTo(8, 58)
        ..lineTo(32, 56)
        ..close(),
      head,
    );
    canvas.drawCircle(const Offset(50, 50), 9, _fill(const Color(0xFFFFB2C6)));
  }

  void _together(Canvas canvas) {
    canvas.drawCircle(const Offset(34, 40), 20, _fill(const Color(0xFFB8E0F5)));
    canvas.drawCircle(const Offset(66, 40), 20, _fill(const Color(0xFFFFE08A)));
    final double s = 1.5;
    final Offset c = const Offset(50, 70);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy + 10 * s)
        ..cubicTo(
          c.dx - 24 * s,
          c.dy - 2 * s,
          c.dx - 10 * s,
          c.dy - 16 * s,
          c.dx,
          c.dy - 6 * s,
        )
        ..cubicTo(
          c.dx + 10 * s,
          c.dy - 16 * s,
          c.dx + 24 * s,
          c.dy - 2 * s,
          c.dx,
          c.dy + 10 * s,
        ),
      _fill(const Color(0xFFFF9EB6)),
    );
  }

  void _blanket(Canvas canvas) {
    const Rect r = Rect.fromLTWH(8, 20, 84, 62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(8)),
      _fill(const Color(0xFFFFFFFF)),
    );
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)));
    for (int i = 0; i < 6; i++) {
      for (int j = 0; j < 5; j++) {
        if ((i + j).isEven) {
          canvas.drawRect(
            Rect.fromLTWH(8 + i * 14, 20 + j * 12.4, 14, 12.4),
            _fill(const Color(0xFFFFB2C6)),
          );
        }
      }
    }
    canvas.restore();
  }

  void _plates(Canvas canvas) {
    for (int i = 0; i < 3; i++) {
      final Rect r = Rect.fromLTWH(14, 56 - i * 14.0, 72, 26);
      canvas.drawOval(r, _fill(const Color(0xFFFFB2C6)));
      canvas.drawOval(r.deflate(3), _fill(const Color(0xFFFFFFFF)));
    }
  }

  void _fruits(Canvas canvas) {
    canvas.drawCircle(const Offset(36, 56), 26, _fill(const Color(0xFFF07E7E)));
    canvas.drawCircle(const Offset(28, 46), 7, _fill(const Color(0x66FFFFFF)));
    canvas.drawLine(
      const Offset(36, 30),
      const Offset(38, 18),
      _stroke(const Color(0xFF8B5E3C), 3),
    );
    canvas.drawOval(const Rect.fromLTWH(38, 16, 16, 9), _fill(_leaf));
    canvas.drawCircle(const Offset(68, 68), 20, _fill(const Color(0xFFFFB86B)));
    canvas.drawCircle(const Offset(62, 62), 5, _fill(const Color(0x66FFFFFF)));
  }

  void _grapes(Canvas canvas) {
    final Paint grape = _fill(const Color(0xFF9B7BD6));
    for (int row = 0; row < 4; row++) {
      for (int i = 0; i <= 3 - row; i++) {
        canvas.drawCircle(
          Offset(30 + i * 15 + row * 7.5, 34 + row * 14),
          8.5,
          grape,
        );
      }
    }
    canvas.drawLine(
      const Offset(50, 34),
      const Offset(50, 18),
      _stroke(const Color(0xFF8B5E3C), 3),
    );
    canvas.drawOval(const Rect.fromLTWH(50, 10, 22, 12), _fill(_leaf));
  }

  void _tree(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(43, 54, 14, 40),
        const Radius.circular(5),
      ),
      _fill(const Color(0xFFC49A76)),
    );
    final Paint crown = _fill(const Color(0xFF9CCB8A));
    canvas.drawCircle(const Offset(50, 36), 26, crown);
    canvas.drawCircle(const Offset(30, 48), 18, crown);
    canvas.drawCircle(const Offset(70, 48), 18, crown);
  }

  void _fountain(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(10, 66, 80, 26),
      _fill(const Color(0xFFD9D2E6)),
    );
    canvas.drawOval(const Rect.fromLTWH(18, 68, 64, 16), _fill(_water));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 34, 12, 40),
        const Radius.circular(4),
      ),
      _fill(const Color(0xFFC9C0DC)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(30, 18, 40, 30),
      math.pi,
      math.pi,
      false,
      _stroke(_water, 4),
    );
    _drops(canvas, const <Offset>[Offset(28, 46), Offset(72, 46)]);
  }

  void _flowerPatch(Canvas canvas) {
    for (final (double x, double y, Color c) in <(double, double, Color)>[
      (28, 60, const Color(0xFFFFB2C6)),
      (54, 46, const Color(0xFFFFD98A)),
      (74, 66, const Color(0xFFCDB8F5)),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x, 92), _stroke(_leaf, 3));
      for (int i = 0; i < 5; i++) {
        final double a = i * 2 * math.pi / 5;
        canvas.drawCircle(
          Offset(x + math.cos(a) * 8, y + math.sin(a) * 8),
          7,
          _fill(c),
        );
      }
      canvas.drawCircle(Offset(x, y), 5, _fill(const Color(0xFFFFE08A)));
    }
  }

  void _mat(Canvas canvas) {
    const Rect r = Rect.fromLTWH(22, 8, 56, 84);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(6)),
      _fill(const Color(0xFF3F8F8F)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.deflate(5), const Radius.circular(4)),
      _stroke(const Color(0xFFFFE08A), 2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(36, 56)
        ..lineTo(36, 40)
        ..quadraticBezierTo(50, 20, 64, 40)
        ..lineTo(64, 56),
      _stroke(const Color(0xFFFFE08A), 2.5),
    );
    final Paint fringe = _stroke(const Color(0xFFFFE08A), 2);
    for (int i = 0; i < 6; i++) {
      canvas.drawLine(Offset(26 + i * 9.5, 8), Offset(26 + i * 9.5, 3), fringe);
      canvas.drawLine(
        Offset(26 + i * 9.5, 92),
        Offset(26 + i * 9.5, 97),
        fringe,
      );
    }
  }

  void _lantern(Canvas canvas) {
    canvas.drawCircle(
      const Offset(50, 54),
      44,
      Paint()
        ..shader =
            const RadialGradient(
              colors: <Color>[Color(0x88FFE3A0), Color(0x00FFE3A0)],
            ).createShader(
              Rect.fromCircle(center: const Offset(50, 54), radius: 44),
            ),
    );
    canvas.drawLine(
      const Offset(50, 10),
      const Offset(50, 24),
      _stroke(const Color(0xFF7C7099), 3),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 24, 32, 44),
        const Radius.circular(8),
      ),
      _fill(const Color(0xFFFFD98A)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 20, 40, 8),
        const Radius.circular(4),
      ),
      _fill(const Color(0xFF7C7099)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 64, 40, 8),
        const Radius.circular(4),
      ),
      _fill(const Color(0xFF7C7099)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(43, 36, 14, 22),
      _fill(const Color(0xFFFFF2C2)),
    );
  }

  void _hand(Canvas canvas, Offset base, double flip) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(flip, 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -4, 26, 32),
        const Radius.circular(10),
      ),
      _fill(_skin),
    );
    for (int i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            -13 + i * 6.6,
            -22 + (i == 1 || i == 2 ? -4 : 0),
            5.6,
            24,
          ),
          const Radius.circular(3),
        ),
        _fill(_skin),
      );
    }
    canvas.restore();
  }

  void _hands(Canvas canvas) {
    _hand(canvas, const Offset(32, 58), 1);
    _hand(canvas, const Offset(68, 58), -1);
    _drops(canvas, const <Offset>[
      Offset(50, 16),
      Offset(24, 24),
      Offset(76, 24),
      Offset(50, 88),
    ]);
  }

  void _mouthNose(Canvas canvas) {
    canvas.drawCircle(const Offset(50, 50), 38, _fill(_skin));
    canvas.drawPath(
      Path()
        ..moveTo(50, 32)
        ..lineTo(40, 54)
        ..quadraticBezierTo(50, 60, 60, 54)
        ..close(),
      _fill(const Color(0xFFF2B392)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(34, 56, 32, 22),
      0.2,
      2.7,
      false,
      _stroke(const Color(0xFFE0788C), 4),
    );
    _drops(canvas, const <Offset>[Offset(86, 30), Offset(14, 30)]);
  }

  void _face(Canvas canvas) {
    canvas.drawCircle(const Offset(50, 50), 38, _fill(_skin));
    canvas.drawCircle(const Offset(36, 44), 4.5, _fill(_ink));
    canvas.drawCircle(const Offset(64, 44), 4.5, _fill(_ink));
    canvas.drawCircle(const Offset(28, 58), 6, _fill(const Color(0x66FF9EB0)));
    canvas.drawCircle(const Offset(72, 58), 6, _fill(const Color(0x66FF9EB0)));
    canvas.drawArc(
      const Rect.fromLTWH(36, 54, 28, 18),
      0.2,
      2.7,
      false,
      _stroke(_ink, 3),
    );
    _drops(canvas, const <Offset>[
      Offset(14, 20),
      Offset(86, 20),
      Offset(50, 94),
    ]);
  }

  void _arms(Canvas canvas) {
    final Paint arm = _stroke(const Color(0xFFFFE6D0), 16);
    canvas.drawLine(const Offset(24, 30), const Offset(60, 66), arm);
    canvas.drawLine(const Offset(60, 66), const Offset(84, 40), arm);
    canvas.drawCircle(const Offset(60, 66), 8, _fill(const Color(0xFFF2B392)));
    canvas.drawCircle(const Offset(86, 38), 9, _fill(_skin));
    _drops(canvas, const <Offset>[
      Offset(40, 22),
      Offset(80, 72),
      Offset(24, 62),
    ]);
  }

  void _head(Canvas canvas) {
    canvas.drawCircle(const Offset(50, 58), 32, _fill(_skin));
    canvas.drawCircle(const Offset(40, 62), 3.5, _fill(_ink));
    canvas.drawCircle(const Offset(60, 62), 3.5, _fill(_ink));
    canvas.drawArc(
      const Rect.fromLTWH(40, 66, 20, 12),
      0.2,
      2.7,
      false,
      _stroke(_ink, 2.5),
    );
    canvas.save();
    canvas.translate(50, 24);
    canvas.rotate(math.pi);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, -4, 32, 20),
        const Radius.circular(9),
      ),
      _fill(const Color(0xFFF2C4A0)),
    );
    canvas.restore();
    _drops(canvas, const <Offset>[
      Offset(24, 20),
      Offset(78, 18),
      Offset(88, 40),
    ]);
  }

  void _feet(Canvas canvas) {
    for (final double x in <double>[30, 68]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 7, 12, 14, 38),
          const Radius.circular(6),
        ),
        _fill(const Color(0xFFFFE6D0)),
      );
      canvas.drawOval(Rect.fromLTWH(x - 14, 44, 30, 34), _fill(_skin));
      for (int i = 0; i < 4; i++) {
        canvas.drawCircle(Offset(x - 10 + i * 7.5, 46), 3.6, _fill(_skin));
      }
    }
    _drops(canvas, const <Offset>[
      Offset(50, 86),
      Offset(14, 84),
      Offset(86, 84),
    ]);
  }

  void _eye(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(6, 50)
        ..quadraticBezierTo(50, 8, 94, 50)
        ..quadraticBezierTo(50, 92, 6, 50),
      _fill(const Color(0xFFFFFFFF)),
    );
    canvas.drawCircle(const Offset(50, 50), 18, _fill(const Color(0xFF9B7B52)));
    canvas.drawCircle(const Offset(50, 50), 9, _fill(_ink));
    canvas.drawCircle(
      const Offset(45, 45),
      3.5,
      _fill(const Color(0xFFFFFFFF)),
    );
  }

  void _stars(Canvas canvas) {
    void star(Offset c, double r) {
      final Path p = Path();
      for (int i = 0; i < 10; i++) {
        final double a = -math.pi / 2 + i * math.pi / 5;
        final double rr = i.isEven ? r : r * 0.45;
        final Offset o = c + Offset(math.cos(a), math.sin(a)) * rr;
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(p..close(), _fill(const Color(0xFFFFE08A)));
    }

    canvas.drawCircle(const Offset(50, 50), 44, _fill(const Color(0xFF5B65B0)));
    star(const Offset(38, 40), 12);
    star(const Offset(64, 32), 8);
    star(const Offset(60, 62), 10);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(28, 68), radius: 11)),
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(33, 65), radius: 10)),
      ),
      _fill(const Color(0xFFFFF1C2)),
    );
  }

  void _basket(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(18, 20, 64, 30),
      _stroke(const Color(0xFFC29A6E), 5),
    );
    canvas.drawCircle(const Offset(38, 46), 10, _fill(const Color(0xFFF07E7E)));
    canvas.drawCircle(const Offset(56, 42), 10, _fill(const Color(0xFFFFB86B)));
    canvas.drawCircle(const Offset(68, 48), 9, _fill(const Color(0xFF9B7BD6)));
    canvas.drawPath(
      Path()
        ..moveTo(12, 50)
        ..lineTo(88, 50)
        ..lineTo(78, 90)
        ..lineTo(22, 90)
        ..close(),
      _fill(const Color(0xFFDDB88F)),
    );
    canvas.drawLine(
      const Offset(18, 66),
      const Offset(82, 66),
      _stroke(const Color(0xFFC29A6E), 3),
    );
    final Offset c = const Offset(50, 72);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx, c.dy + 8)
        ..cubicTo(c.dx - 16, c.dy - 2, c.dx - 8, c.dy - 12, c.dx, c.dy - 4)
        ..cubicTo(c.dx + 8, c.dy - 12, c.dx + 16, c.dy - 2, c.dx, c.dy + 8),
      _fill(const Color(0xFFFF9EB6)),
    );
  }

  void _drop(Canvas canvas) {
    canvas.drawCircle(
      const Offset(50, 56),
      44,
      Paint()
        ..shader =
            const RadialGradient(
              colors: <Color>[Color(0x88BEE6FF), Color(0x00BEE6FF)],
            ).createShader(
              Rect.fromCircle(center: const Offset(50, 56), radius: 44),
            ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(50, 12)
        ..cubicTo(78, 42, 82, 58, 68, 74)
        ..cubicTo(56, 88, 44, 88, 32, 74)
        ..cubicTo(18, 58, 22, 42, 50, 12),
      _fill(const Color(0xFF8EC5EE)),
    );
    canvas.drawOval(
      const Rect.fromLTWH(34, 44, 10, 20),
      _fill(const Color(0x99FFFFFF)),
    );
  }

  @override
  bool shouldRepaint(StoryIconPainter old) => old.icon != icon;
}
