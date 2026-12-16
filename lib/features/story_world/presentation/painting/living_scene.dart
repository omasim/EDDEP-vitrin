import 'dart:math' as math;
import 'dart:ui';

/// What makes a still picture of a world come alive: parts of it that move and
/// small lights drawn over it.
///
/// Everything is measured in the picture's own pixels. Time runs from 0 to 1
/// over [LivingScene.period]; every motion does a whole number of turns in it,
/// so it repeats without a jump, and at time 0 the picture is exactly the
/// still one.
class LivingScene {
  const LivingScene({
    required this.size,
    this.motions = const <Motion>[],
    this.effects = const <Effect>[],
    this.still = const <Rect>[],
  });

  static const Duration period = Duration(seconds: 12);

  /// Size of the picture.
  final Size size;
  final List<Motion> motions;
  final List<Effect> effects;

  /// Places that never move (Lila).
  final List<Rect> still;

  static const double _stillEdge = 18;

  /// How far the point ([x], [y]) of the picture is moved at time [t].
  Offset shiftAt(double x, double y, double t) {
    double dx = 0;
    double dy = 0;
    for (final Motion motion in motions) {
      final double weight = motion.region.weight(x, y);
      if (weight == 0) continue;
      final Offset shift = motion.weighted(x, y, t, weight);
      dx += shift.dx;
      dy += shift.dy;
    }
    if (dx == 0 && dy == 0) return Offset.zero;
    for (final Rect rect in still) {
      final double outside = math.max(
        math.max(rect.left - x, x - rect.right),
        math.max(rect.top - y, y - rect.bottom),
      );
      final double keep = (outside / _stillEdge).clamp(0.0, 1.0);
      dx *= keep;
      dy *= keep;
    }
    final double border =
        (math.min(math.min(x, size.width - x), math.min(y, size.height - y)) /
                24)
            .clamp(0.0, 1.0);
    return Offset(dx * border, dy * border);
  }

  /// Where a point of the still picture is at time [t].
  Offset moved(Offset point, double t) =>
      point + shiftAt(point.dx, point.dy, t);
}

/// A soft-edged part of a picture: a rounded shape around [centre], and
/// optionally a thin stalk from it to [stalk] (a stick, a stem, a string).
class Region {
  const Region(
    this.x,
    this.y,
    this.rx,
    this.ry, {
    this.stalk,
    this.stalkWidth = 14,
  });

  final double x;
  final double y;
  final double rx;
  final double ry;
  final Offset? stalk;
  final double stalkWidth;

  Offset get centre => Offset(x, y);

  /// 1 inside, 0 well outside, smooth between.
  double weight(double px, double py) {
    double best = 0;
    final double nx = (px - x).abs() / rx;
    final double ny = (py - y).abs() / ry;
    if (nx < 1.3 && ny < 1.3) {
      final double d = math.sqrt(
        math.sqrt(nx * nx * nx * nx + ny * ny * ny * ny),
      );
      best = _smooth((1.3 - d) / 0.45);
    }
    final Offset? end = stalk;
    if (end != null && best < 1) {
      final double ax = end.dx - x;
      final double ay = end.dy - y;
      final double along =
          (((px - x) * ax + (py - y) * ay) / (ax * ax + ay * ay)).clamp(
            0.0,
            1.0,
          );
      final double ex = px - x - ax * along;
      final double ey = py - y - ay * along;
      final double d = math.sqrt(ex * ex + ey * ey) / stalkWidth;
      best = math.max(best, _smooth((2 - d)));
    }
    return best;
  }

  static double _smooth(double v) {
    final double c = v.clamp(0.0, 1.0);
    return c * c * (3 - 2 * c);
  }
}

/// A swing that starts at 0.
double _wave(double t, int cycles, double phase) =>
    math.sin(2 * math.pi * (cycles * t + phase)) -
    math.sin(2 * math.pi * phase);

/// How one part of a picture moves.
abstract class Motion {
  const Motion(this.region, {this.cycles = 1, this.phase = 0});

  final Region region;

  /// Whole swings per [LivingScene.period].
  final int cycles;
  final double phase;

  /// The move of a point wholly inside the region.
  Offset shift(double x, double y, double t);

  /// The move of a point that belongs to the region only by [weight].
  Offset weighted(double x, double y, double t, double weight) =>
      shift(x, y, t) * weight;
}

/// Floats to and fro along [by].
class Drift extends Motion {
  const Drift(super.region, this.by, {super.cycles, super.phase});

  final Offset by;

  @override
  Offset shift(double x, double y, double t) => by * _wave(t, cycles, phase);
}

/// Rocks around [pivot] by up to [angle] radians.
class Rock extends Motion {
  const Rock(super.region, this.pivot, this.angle, {super.cycles, super.phase});

  final Offset pivot;
  final double angle;

  @override
  Offset shift(double x, double y, double t) => weighted(x, y, t, 1);

  // Turning by part of the angle (not moving part of the way) keeps round
  // things round at their soft edges.
  @override
  Offset weighted(double x, double y, double t, double weight) {
    final double a = weight * angle * _wave(t, cycles, phase);
    final double c = math.cos(a);
    final double s = math.sin(a);
    final double dx = x - pivot.dx;
    final double dy = y - pivot.dy;
    return Offset(dx * c - dy * s - dx, dx * s + dy * c - dy);
  }
}

/// Grows and shrinks around the region's centre, separately across and down
/// (a drum's bounce, a butterfly's wings).
class Breathe extends Motion {
  const Breathe(
    super.region, {
    this.across = 0,
    this.down = 0,
    super.cycles,
    super.phase,
  });

  final double across;
  final double down;

  @override
  Offset shift(double x, double y, double t) {
    final double w = _wave(t, cycles, phase);
    return Offset((x - region.x) * across * w, (y - region.y) * down * w);
  }
}

/// Goes round in a small circle.
class Circle extends Motion {
  const Circle(super.region, this.radius, {super.cycles, super.phase});

  final double radius;

  @override
  Offset shift(double x, double y, double t) {
    final double a = 2 * math.pi * (cycles * t + phase);
    final double a0 = 2 * math.pi * phase;
    return Offset(
      radius * (math.cos(a) - math.cos(a0)),
      radius * (math.sin(a) - math.sin(a0)),
    );
  }
}

/// Rings spreading over water from the region's centre.
class Ripple extends Motion {
  const Ripple(
    super.region, {
    required this.height,
    required this.length,
    super.cycles,
  });

  final double height;
  final double length;

  @override
  Offset shift(double x, double y, double t) {
    final double dx = x - region.x;
    final double dy = (y - region.y) * region.rx / region.ry;
    final double k = 2 * math.pi * math.sqrt(dx * dx + dy * dy) / length;
    return Offset(
      0,
      height * (math.sin(k - 2 * math.pi * cycles * t) - math.sin(k)),
    );
  }
}

/// Something drawn over a picture. [scene] gives where a point of the still
/// picture is now, so lights stay on the things they belong to.
abstract class Effect {
  const Effect();

  void paint(Canvas canvas, LivingScene scene, double t);
}

Paint _light(Offset at, double radius, Color color, double strength) => Paint()
  ..blendMode = BlendMode.plus
  ..shader = Gradient.radial(at, radius, <Color>[
    color.withValues(alpha: strength),
    color.withValues(alpha: 0),
  ]);

/// A soft light that grows and fades.
class Glow extends Effect {
  const Glow(
    this.at,
    this.radius, {
    this.color = const Color(0xFFFFC46B),
    this.strength = 0.5,
    this.cycles = 4,
  });

  final Offset at;
  final double radius;
  final Color color;
  final double strength;
  final int cycles;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final double beat =
        0.5 + 0.5 * math.sin(2 * math.pi * (cycles * t + at.dx / 97));
    final Offset p = scene.moved(at, t);
    final double r = radius * (0.85 + 0.3 * beat);
    canvas.drawCircle(
      p,
      r,
      _light(p, r, color, strength * (0.35 + 0.65 * beat)),
    );
  }
}

/// Four-pointed sparkles that come and go.
class Twinkles extends Effect {
  const Twinkles(this.at, {this.radius = 9, this.cycles = 4});

  final List<Offset> at;
  final double radius;
  final int cycles;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final Paint paint = Paint()..blendMode = BlendMode.plus;
    for (int i = 0; i < at.length; i++) {
      final double beat = math.max(
        0,
        math.sin(2 * math.pi * (cycles * t + i * 0.618)),
      );
      if (beat == 0) continue;
      final Offset p = scene.moved(at[i], t);
      final double r = radius * beat;
      final double w = r * 0.22;
      paint.color = Color.fromRGBO(255, 244, 214, 0.9 * beat);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - r)
          ..quadraticBezierTo(p.dx + w, p.dy - w, p.dx + r, p.dy)
          ..quadraticBezierTo(p.dx + w, p.dy + w, p.dx, p.dy + r)
          ..quadraticBezierTo(p.dx - w, p.dy + w, p.dx - r, p.dy)
          ..quadraticBezierTo(p.dx - w, p.dy - w, p.dx, p.dy - r),
        paint,
      );
    }
  }
}

/// A light running along the path of hearts, from the first heart to the last.
class RunningLight extends Effect {
  const RunningLight(this.path, {this.radius = 24, this.cycles = 3});

  final List<Offset> path;
  final double radius;
  final int cycles;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    for (int i = 0; i < path.length; i++) {
      final double beat = math.max(
        0,
        math.sin(2 * math.pi * (cycles * t - i / 9)),
      );
      if (beat < 0.05) continue;
      final Offset p = scene.moved(path[i], t);
      canvas.drawCircle(
        p,
        radius,
        _light(p, radius, const Color(0xFFFF9BE8), 0.75 * beat * beat),
      );
    }
  }
}

/// The turning lamp of a lighthouse: two opposite beams that swing round.
class Lighthouse extends Effect {
  const Lighthouse(this.lamp, {required this.reach, this.cycles = 3});

  final Offset lamp;
  final double reach;
  final int cycles;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final Offset from = scene.moved(lamp, t);
    for (final double half in const <double>[0, math.pi]) {
      final double turn = 2 * math.pi * cycles * t + half;
      // Seen from the side: long when it points across, short and bright when
      // it points towards the child.
      final double across = math.cos(turn);
      final double front = (math.sin(turn) + 1) / 2;
      final double length = reach * across;
      final double spread = reach * (0.1 + 0.07 * front);
      final Offset end = from + Offset(length, reach * 0.03 * front);
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy - 8)
          ..lineTo(end.dx, end.dy - spread)
          ..lineTo(end.dx, end.dy + spread)
          ..lineTo(from.dx, from.dy + 8)
          ..close(),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.linear(
            from,
            length.abs() < 1 ? from + const Offset(1, 0) : end,
            <Color>[
              const Color(0xFFFFE3A3).withValues(alpha: 0.35 + 0.4 * front),
              const Color(0x00FFE3A3),
            ],
          ),
      );
      final double flare = math.pow(front, 8).toDouble();
      canvas.drawCircle(
        from,
        reach * 0.2,
        _light(from, reach * 0.2, const Color(0xFFFFE9B8), 0.2 + 0.6 * flare),
      );
    }
  }
}

/// Snow falling gently over [area].
class Snowfall extends Effect {
  const Snowfall(this.area, {this.count = 60, this.radius = 5});

  final Rect area;
  final int count;
  final double radius;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final math.Random random = math.Random(11);
    final Paint paint = Paint();
    for (int i = 0; i < count; i++) {
      final double x = random.nextDouble() * area.width;
      final double y = random.nextDouble();
      final double size = radius * (0.4 + random.nextDouble() * 0.6);
      final int falls = 1 + random.nextInt(2);
      final double down = (y + falls * t) % 1;
      final double sway = 10 * math.sin(2 * math.pi * (3 * t + y));
      // Flakes appear and vanish softly at the edges of their fall.
      final double alpha = math.min(1, math.min(down, 1 - down) * 6);
      paint.color = Color.fromRGBO(255, 255, 255, 0.9 * alpha);
      canvas.drawCircle(
        Offset(area.left + x + sway, area.top + down * area.height),
        size,
        paint,
      );
    }
  }
}

/// Drops springing from a fountain and falling back.
class Fountain extends Effect {
  const Fountain(this.top, {required this.spread, required this.height});

  final Offset top;
  final double spread;
  final double height;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final Offset from = scene.moved(top, t);
    final Paint paint = Paint();
    for (int i = 0; i < 18; i++) {
      final double life = (t * 14 + i * 0.381) % 1;
      final double side = (i % 6 - 2.5) / 2.5;
      final Offset p =
          from +
          Offset(side * spread * life, -height * 4 * life * (1 - life * 1.25));
      paint.color = Color.fromRGBO(214, 244, 255, 0.95 * (1 - life * 0.6));
      canvas.drawCircle(p, 2.6, paint);
    }
  }
}

/// Now and then a star slides across the sky.
class ShootingStar extends Effect {
  const ShootingStar(this.from, this.to, {this.cycles = 2});

  final Offset from;
  final Offset to;
  final int cycles;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    final double life = (t * cycles) % 1 * 4;
    if (life >= 1 || life == 0) return;
    final Offset head = Offset.lerp(from, to, life)!;
    final Offset tail = Offset.lerp(from, to, math.max(0, life - 0.35))!;
    if ((head - tail).distance < 1) return;
    final double alpha = math.sin(math.pi * life);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..shader = Gradient.linear(tail, head, <Color>[
          const Color(0x00FFF4D6),
          Color.fromRGBO(255, 244, 214, alpha),
        ]),
    );
  }
}

/// Little lights travelling round an ellipse (the rings around the sun).
class RingLights extends Effect {
  const RingLights(this.centre, this.rx, this.ry, {this.count = 12});

  final Offset centre;
  final double rx;
  final double ry;
  final int count;

  @override
  void paint(Canvas canvas, LivingScene scene, double t) {
    for (int i = 0; i < count; i++) {
      final double a = 2 * math.pi * (t + i / count);
      final Offset p = centre + Offset(rx * math.cos(a), ry * math.sin(a));
      // Behind the sun the lights are hidden.
      final double depth = math.sin(a);
      if (depth < -0.35) continue;
      final double r = 10 + 7 * depth.abs();
      canvas.drawCircle(p, r, _light(p, r, const Color(0xFFFFE3FF), 0.9));
    }
  }
}
