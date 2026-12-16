import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../../domain/story_world.dart';
import '../../../world_map/presentation/painting/child_drawing.dart';
import '../state/story_player_state.dart';

/// Shared base of the story pictures. A picture is redrawn continuously from
/// the current story state, the calm loop clock and how far each new element
/// has grown in.
abstract class StagePainter extends CustomPainter {
  const StagePainter({
    required this.state,
    required this.cycle,
    required this.moving,
    required this.grow,
  });

  final StoryPlayerState state;

  /// Looping clock, 0..1.
  final double cycle;

  /// False with reduced motion: pictures show their resting pose.
  final bool moving;

  /// How far the element named by a milestone or scene has grown in (0..1).
  final double Function(String key) grow;

  bool has(String milestone) => state.done.contains(milestone);
  bool inScene(List<String> names) => names.contains(state.scene);

  /// Gentle repeating motion in -1..1; [multiple] must be a whole number.
  double wave(int multiple, [double phase = 0]) =>
      moving ? math.sin(2 * math.pi * (cycle * multiple + phase)) : 0;

  @override
  bool shouldRepaint(covariant StagePainter old) => true;
}

/// Vertical sky gradient over the whole picture.
void paintSky(
  Canvas canvas,
  Size size,
  List<Color> colors, [
  List<double>? stops,
]) {
  final Rect rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      ).createShader(rect),
  );
}

/// A soft rolling hill from [y] down to the bottom.
void paintHill(
  Canvas canvas,
  Size size,
  double y,
  double amplitude,
  Color color, [
  double waves = 1,
  double phase = 0,
]) {
  final Path path = Path()..moveTo(0, size.height);
  path.lineTo(0, y);
  for (double x = 0; x <= size.width; x += 4) {
    path.lineTo(
      x,
      y + math.sin(x / size.width * math.pi * 2 * waves + phase) * amplitude,
    );
  }
  path
    ..lineTo(size.width, size.height)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}

void paintStar(Canvas canvas, Offset c, double r, Color color) {
  final Path p = Path();
  for (int i = 0; i < 10; i++) {
    final double a = -math.pi / 2 + i * math.pi / 5;
    final double rr = i.isEven ? r : r * 0.45;
    final Offset o = c + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  canvas.drawPath(p..close(), Paint()..color = color);
}

void paintHeart(Canvas canvas, Offset c, double s, Color color) {
  canvas.drawPath(
    Path()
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
      ..close(),
    Paint()..color = color,
  );
}

/// A glowing lantern with its top at [top]. With [groundY] it stands on a
/// slim post that reaches the ground; without it, it hangs.
void paintLantern(
  Canvas canvas,
  Offset top,
  double height,
  double glow, {
  double? groundY,
}) {
  final Rect body = Rect.fromCenter(
    center: top + Offset(0, height * 0.55),
    width: height * 0.34,
    height: height * 0.56,
  );
  final Paint metal = Paint()
    ..color = const Color(0xFF7C7099)
    ..strokeCap = StrokeCap.round;
  canvas.drawCircle(
    body.center,
    height * 0.9,
    Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              const Color(0xFFFFE3A0).withValues(alpha: 0.55 * glow),
              const Color(0x00FFE3A0),
            ],
          ).createShader(
            Rect.fromCircle(center: body.center, radius: height * 0.9),
          ),
  );
  if (groundY != null) {
    canvas.drawLine(
      body.bottomCenter,
      Offset(body.center.dx, groundY),
      metal..strokeWidth = height * 0.05,
    );
  } else {
    canvas.drawLine(
      top,
      top + Offset(0, height * 0.22),
      metal..strokeWidth = height * 0.04,
    );
  }
  canvas.drawRRect(
    RRect.fromRectAndRadius(body, Radius.circular(height * 0.09)),
    Paint()
      ..color = Color.lerp(
        const Color(0xFFFFD98A),
        const Color(0xFFFFF0B8),
        glow,
      )!,
  );
  final Paint bar = Paint()
    ..color = const Color(0xFF7C7099).withValues(alpha: 0.55)
    ..strokeWidth = height * 0.02;
  canvas.drawLine(body.topCenter, body.bottomCenter, bar);
  canvas.drawLine(
    body.centerLeft + Offset(height * 0.07, 0),
    body.bottomLeft + Offset(height * 0.07, 0),
    bar..color = const Color(0x00000000),
  );
  final Paint cap = Paint()..color = const Color(0xFF7C7099);
  for (final Offset edge in <Offset>[body.topCenter, body.bottomCenter]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: edge,
          width: body.width * 1.25,
          height: height * 0.08,
        ),
        Radius.circular(height * 0.03),
      ),
      cap,
    );
  }
}

/// A little flower head with petals, used where the big flower painter would
/// be too large.
void paintFlowerHead(
  Canvas canvas,
  Offset c,
  double r,
  Color petal, {
  double open = 1,
}) {
  final Paint p = Paint()..color = petal;
  for (int i = 0; i < 6; i++) {
    final double a = i * math.pi / 3;
    canvas.drawCircle(
      c + Offset(math.cos(a), math.sin(a)) * r * 0.62 * open,
      r * 0.5 * open,
      p,
    );
  }
  canvas.drawCircle(
    c,
    r * 0.42 * open,
    Paint()..color = const Color(0xFFFFD36B),
  );
}

/// The child characters of the stories as friendly, softly rounded figures.
/// (Their photographic portraits show who is speaking.)
void paintCharacter(
  Canvas canvas,
  Speaker who,
  Offset feet,
  double height, {
  Offset? leftHand,
  Offset? rightHand,
}) {
  switch (who) {
    case Speaker.lila:
      drawChild(
        canvas,
        feet: feet,
        height: height,
        skin: const Color(0xFFF6D3B3),
        hair: const Color(0xFF8A5A3C),
        top: const Color(0xFFC9B3EA),
        bottom: const Color(0xFFC9B3EA),
        dress: true,
        pigtails: true,
        leftHand: leftHand,
        rightHand: rightHand,
      );
    case Speaker.mina:
      drawChild(
        canvas,
        feet: feet,
        height: height,
        skin: const Color(0xFFD9A47A),
        hair: const Color(0xFF4A2F26),
        top: const Color(0xFFFFE08A),
        bottom: const Color(0xFFFFE08A),
        dress: true,
        pigtails: true,
        leftHand: leftHand,
        rightHand: rightHand,
      );
    case Speaker.efe:
      drawChild(
        canvas,
        feet: feet,
        height: height,
        skin: const Color(0xFFF6D3B3),
        hair: const Color(0xFF7A4A2E),
        top: const Color(0xFF6FA98A),
        bottom: const Color(0xFFC8B48F),
        leftHand: leftHand,
        rightHand: rightHand,
      );
    case Speaker.can:
      drawChild(
        canvas,
        feet: feet,
        height: height,
        skin: const Color(0xFFF0C9A0),
        hair: const Color(0xFF7A4A2E),
        top: const Color(0xFF5F9E80),
        bottom: const Color(0xFFC8B48F),
        leftHand: leftHand,
        rightHand: rightHand,
      );
  }
}

/// A child dressed for prayer: the headscarf covers the whole head including
/// the hairline, the ears and the neck, and the dress has long sleeves and
/// reaches the feet. No hair is drawn at all, so none can show.
///
/// [eyesClosed] gives a peaceful face; [handsFolded] rests the hands at the
/// chest. [feet] is the bottom centre of the figure.
void paintCoveredChild(
  Canvas canvas,
  Offset feet,
  double height, {
  required Color scarf,
  required Color dress,
  bool eyesClosed = false,
  bool handsFolded = false,
}) {
  final double h = height;
  final double headR = h * 0.2;
  final Offset head = feet + Offset(0, -h + headR * 1.25);
  const Color skin = Color(0xFFF6D3B3);
  const Color ink = Color(0xFF4A3B5C);
  final Paint dressPaint = Paint()..color = dress;
  final Paint scarfPaint = Paint()..color = scarf;
  final Paint scarfShade = Paint()
    ..color = Color.lerp(scarf, const Color(0xFF000000), 0.08)!;

  // Shoes peek out under the long dress.
  for (final double side in <double>[-1, 1]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: feet + Offset(side * h * 0.09, -h * 0.02),
        width: h * 0.15,
        height: h * 0.06,
      ),
      Paint()..color = const Color(0xFFB39BD8),
    );
  }

  // Long dress down to the feet.
  canvas.drawPath(
    Path()
      ..moveTo(feet.dx - h * 0.2, feet.dy - h * 0.6)
      ..lineTo(feet.dx + h * 0.2, feet.dy - h * 0.6)
      ..quadraticBezierTo(
        feet.dx + h * 0.36,
        feet.dy - h * 0.25,
        feet.dx + h * 0.3,
        feet.dy - h * 0.04,
      )
      ..lineTo(feet.dx - h * 0.3, feet.dy - h * 0.04)
      ..quadraticBezierTo(
        feet.dx - h * 0.36,
        feet.dy - h * 0.25,
        feet.dx - h * 0.2,
        feet.dy - h * 0.6,
      )
      ..close(),
    dressPaint,
  );

  // Long sleeves.
  final Paint sleeve = Paint()
    ..color = dress
    ..style = PaintingStyle.stroke
    ..strokeWidth = h * 0.1
    ..strokeCap = StrokeCap.round;
  final Offset shoulderL = feet + Offset(-h * 0.19, -h * 0.55);
  final Offset shoulderR = feet + Offset(h * 0.19, -h * 0.55);
  final Offset handL = handsFolded
      ? feet + Offset(-h * 0.05, -h * 0.47)
      : feet + Offset(-h * 0.27, -h * 0.28);
  final Offset handR = handsFolded
      ? feet + Offset(h * 0.05, -h * 0.47)
      : feet + Offset(h * 0.27, -h * 0.28);
  canvas.drawLine(shoulderL, handL, sleeve);
  canvas.drawLine(shoulderR, handR, sleeve);
  canvas.drawCircle(handL, h * 0.05, Paint()..color = skin);
  canvas.drawCircle(handR, h * 0.05, Paint()..color = skin);

  // Headscarf: a wide shape over the whole head that drapes over the
  // shoulders. It is drawn first; the face shows through an opening inside it.
  canvas.drawPath(
    Path()
      ..moveTo(head.dx - headR * 1.15, head.dy)
      ..cubicTo(
        head.dx - headR * 1.2,
        head.dy - headR * 1.45,
        head.dx + headR * 1.2,
        head.dy - headR * 1.45,
        head.dx + headR * 1.15,
        head.dy,
      )
      ..cubicTo(
        head.dx + headR * 1.35,
        head.dy + headR * 1.1,
        head.dx + headR * 1.7,
        head.dy + headR * 1.9,
        head.dx + headR * 1.25,
        head.dy + headR * 2.3,
      )
      ..quadraticBezierTo(
        head.dx,
        head.dy + headR * 2.6,
        head.dx - headR * 1.25,
        head.dy + headR * 2.3,
      )
      ..cubicTo(
        head.dx - headR * 1.7,
        head.dy + headR * 1.9,
        head.dx - headR * 1.35,
        head.dy + headR * 1.1,
        head.dx - headR * 1.15,
        head.dy,
      )
      ..close(),
    scarfPaint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(head.dx - headR * 1.15, head.dy)
      ..cubicTo(
        head.dx - headR * 1.2,
        head.dy - headR * 1.45,
        head.dx + headR * 1.2,
        head.dy - headR * 1.45,
        head.dx + headR * 1.15,
        head.dy,
      )
      ..cubicTo(
        head.dx + headR * 0.6,
        head.dy - headR * 0.9,
        head.dx - headR * 0.6,
        head.dy - headR * 0.9,
        head.dx - headR * 1.15,
        head.dy,
      )
      ..close(),
    scarfShade,
  );

  // Face opening, entirely inside the scarf.
  final Rect face = Rect.fromCenter(
    center: head + Offset(0, headR * 0.12),
    width: headR * 1.5,
    height: headR * 1.62,
  );
  canvas.drawOval(face, Paint()..color = skin);
  final Paint cheek = Paint()
    ..color = const Color(0xFFFF9EB0).withValues(alpha: 0.4);
  canvas.drawCircle(
    face.center + Offset(-headR * 0.42, headR * 0.3),
    headR * 0.16,
    cheek,
  );
  canvas.drawCircle(
    face.center + Offset(headR * 0.42, headR * 0.3),
    headR * 0.16,
    cheek,
  );
  if (eyesClosed) {
    final Paint lid = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, headR * 0.06)
      ..strokeCap = StrokeCap.round;
    for (final double side in <double>[-1, 1]) {
      canvas.drawArc(
        Rect.fromCenter(
          center: face.center + Offset(side * headR * 0.3, -headR * 0.02),
          width: headR * 0.3,
          height: headR * 0.2,
        ),
        0.2,
        math.pi - 0.4,
        false,
        lid,
      );
    }
  } else {
    for (final double side in <double>[-1, 1]) {
      canvas.drawCircle(
        face.center + Offset(side * headR * 0.3, -headR * 0.02),
        headR * 0.075,
        Paint()..color = ink,
      );
    }
  }
  canvas.drawArc(
    Rect.fromCenter(
      center: face.center + Offset(0, headR * 0.34),
      width: headR * 0.4,
      height: headR * 0.26,
    ),
    0.15,
    math.pi - 0.3,
    false,
    Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, headR * 0.05)
      ..strokeCap = StrokeCap.round,
  );
}
