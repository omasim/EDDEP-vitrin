import 'package:flutter/rendering.dart';

import '../../domain/story_world.dart';
import 'stage_common.dart';

/// "Abdest Almayı Öğrenelim": at the fountain, Lila shows each part in order.
/// The part being washed glows and drips; finished parts keep a fresh shimmer.
class AblutionStagePainter extends StagePainter {
  const AblutionStagePainter({
    required super.state,
    required super.cycle,
    required super.moving,
    required super.grow,
  });

  static const List<String> order = <String>[
    'hands',
    'mouthNose',
    'face',
    'arms',
    'head',
    'feet',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    paintSky(
      canvas,
      size,
      const <Color>[Color(0xFFCDE6F5), Color(0xFFE9F6EC), Color(0xFFFFF3DC)],
      const <double>[0, 0.5, 0.8],
    );
    paintHill(canvas, size, h * 0.6, h * 0.03, const Color(0xFFB9DDC0), 1);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.78, w, h * 0.22),
      Paint()..color = const Color(0xFFA9DBA5),
    );
    _fountain(canvas, w, h);

    paintCharacter(canvas, Speaker.mina, Offset(w * 0.17, h * 0.96), h * 0.42);

    final Offset feet = Offset(w * 0.64, h * 0.97);
    final double figureH = h * 0.8;
    _highlights(canvas, feet, figureH);
    paintCharacter(canvas, Speaker.lila, feet, figureH);
    _highlightsFront(canvas, feet, figureH);
  }

  void _fountain(Canvas canvas, double w, double h) {
    final Offset base = Offset(w * 0.2, h * 0.72);
    canvas.drawOval(
      Rect.fromCenter(center: base, width: w * 0.32, height: h * 0.1),
      Paint()..color = const Color(0xFFD9D2E6),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: base + Offset(0, -h * 0.005),
        width: w * 0.27,
        height: h * 0.075,
      ),
      Paint()..color = const Color(0xFF8EC5EE),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: base + Offset(0, -h * 0.1),
        width: w * 0.03,
        height: h * 0.18,
      ),
      Paint()..color = const Color(0xFFC9C0DC),
    );
    for (int i = 0; i < 5; i++) {
      final double t = moving ? (cycle * 6 + i / 5) % 1 : i / 5;
      final double x = (t - 0.5) * w * 0.18;
      final double y =
          -h * 0.19 + (4 * t * (1 - t)) * -h * 0.05 + t * t * h * 0.16;
      canvas.drawCircle(
        base + Offset(x, y + h * 0.02),
        h * 0.008,
        Paint()..color = const Color(0xFF8EC5EE),
      );
    }
  }

  Offset _head(Offset feet, double h) => feet + Offset(0, -h + h * 0.21);

  void _highlights(Canvas canvas, Offset feet, double h) {
    // Soft glows behind the figure for finished parts.
    for (final String part in order) {
      if (!has(part)) continue;
      final bool latest = order.lastWhere(has, orElse: () => '') == part;
      final double strength = latest
          ? 0.55 + (moving ? 0.25 * wave(4) : 0)
          : 0.22;
      _paintPart(
        canvas,
        feet,
        h,
        part,
        const Color(0xFFBEE6FF).withValues(alpha: strength),
        latest ? 1.0 : 0.85,
      );
    }
  }

  void _highlightsFront(Canvas canvas, Offset feet, double h) {
    final String? hint = state.dock?.hintOption;
    if (hint != null && !has(hint)) {
      final double pulse = moving ? 0.5 + 0.5 * wave(6) : 0.8;
      _paintPart(
        canvas,
        feet,
        h,
        hint,
        const Color(0xFFFFE9A8).withValues(alpha: 0.65 * pulse),
        1.2,
      );
    }
    final String latest = order.lastWhere(has, orElse: () => '');
    if (latest.isNotEmpty) {
      _drips(canvas, feet, h, latest);
    }
  }

  void _paintPart(
    Canvas canvas,
    Offset feet,
    double h,
    String part,
    Color color,
    double scale,
  ) {
    final Paint fill = Paint()..color = color;
    final double headR = h * 0.21;
    final Offset head = _head(feet, h);
    switch (part) {
      case 'hands':
        for (final double s in <double>[-1, 1]) {
          canvas.drawCircle(
            feet + Offset(s * h * 0.25, -h * 0.36),
            h * 0.08 * scale,
            fill,
          );
        }
      case 'mouthNose':
        canvas.drawCircle(
          head + Offset(0, headR * 0.3),
          headR * 0.42 * scale,
          fill,
        );
      case 'face':
        canvas.drawCircle(head, headR * 1.02 * scale, fill);
      case 'arms':
        final Paint arm = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.13 * scale
          ..strokeCap = StrokeCap.round;
        for (final double s in <double>[-1, 1]) {
          canvas.drawLine(
            feet + Offset(s * h * 0.18, -h * 0.6),
            feet + Offset(s * h * 0.25, -h * 0.36),
            arm,
          );
        }
      case 'head':
        canvas.drawCircle(
          head + Offset(0, -headR * 0.72),
          headR * 0.62 * scale,
          fill,
        );
      case 'feet':
        for (final double s in <double>[-1, 1]) {
          canvas.drawCircle(
            feet + Offset(s * h * 0.1, -h * 0.025),
            h * 0.075 * scale,
            fill,
          );
        }
    }
  }

  void _drips(Canvas canvas, Offset feet, double h, String part) {
    final double headR = h * 0.21;
    final Offset head = _head(feet, h);
    final List<Offset> spots = switch (part) {
      'hands' => <Offset>[
        feet + Offset(-h * 0.25, -h * 0.4),
        feet + Offset(h * 0.25, -h * 0.4),
      ],
      'mouthNose' => <Offset>[
        head + Offset(-headR * 0.2, headR * 0.1),
        head + Offset(headR * 0.2, headR * 0.1),
      ],
      'face' => <Offset>[
        head + Offset(-headR * 0.6, -headR * 0.3),
        head + Offset(headR * 0.6, -headR * 0.3),
      ],
      'arms' => <Offset>[
        feet + Offset(-h * 0.22, -h * 0.5),
        feet + Offset(h * 0.22, -h * 0.5),
      ],
      'head' => <Offset>[
        head + Offset(-headR * 0.4, -headR * 1.1),
        head + Offset(headR * 0.4, -headR * 1.1),
      ],
      _ => <Offset>[
        feet + Offset(-h * 0.1, -h * 0.07),
        feet + Offset(h * 0.1, -h * 0.07),
      ],
    };
    for (int i = 0; i < spots.length; i++) {
      for (int k = 0; k < 3; k++) {
        final double t = moving ? (cycle * 8 + k / 3 + i * 0.17) % 1 : k / 3;
        canvas.drawOval(
          Rect.fromCenter(
            center: spots[i] + Offset(0, t * h * 0.09),
            width: h * 0.014,
            height: h * 0.026,
          ),
          Paint()..color = const Color(0xFF8EC5EE).withValues(alpha: 1 - t),
        );
      }
    }
    if (state.singing) {
      for (int i = 0; i < 4; i++) {
        final double t = moving ? (cycle * 4 + i / 4) % 1 : i / 4;
        paintStar(
          canvas,
          Offset(feet.dx + (i - 1.5) * h * 0.2, feet.dy - h * (0.9 + 0.15 * t)),
          h * 0.02,
          const Color(0xFFFFE08A).withValues(alpha: 1 - t),
        );
      }
    }
  }
}
