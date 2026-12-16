import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/story_world.dart';
import '../painting/living_scene.dart';
import '../painting/sky_island.dart';
import 'living_picture.dart';

/// The sky the child scrolls up into: islands to the left and right of a path
/// of little hearts (as in the opening film), each floating gently.
class IslandSky extends StatefulWidget {
  const IslandSky({
    super.key,
    required this.islands,
    required this.width,
    required this.animate,
    required this.onVisit,
  });

  /// The colour at the top of the map picture, where the sky joins it.
  static const Color horizon = Color(0xFF031437);

  /// Height of the sky for [count] islands on a map [width] wide.
  static double heightFor(int count, double width) =>
      count == 0 ? 0 : width * (count * _step + _margin);

  static const double _step = 0.72;
  static const double _margin = 0.2;
  static const double _islandWidth = 0.64;

  /// From the bottom up.
  final List<SkyIsland> islands;
  final double width;
  final bool animate;
  final ValueChanged<StoryWorld> onVisit;

  @override
  State<IslandSky> createState() => _IslandSkyState();
}

class _IslandSkyState extends State<IslandSky> with TickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  late final AnimationController _inside = AnimationController(
    vsync: this,
    duration: LivingScene.period,
  );

  @override
  void initState() {
    super.initState();
    // Both are created here, never while being disposed.
    _float.value = 0;
    _inside.value = 0;
    if (widget.animate) {
      _float.repeat();
      _inside.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _inside.dispose();
    super.dispose();
  }

  /// Where island [index] (0 = lowest) sits inside the sky.
  Rect _place(int index, double height) {
    final double w = widget.width * IslandSky._islandWidth;
    final double h = w / widget.islands[index].aspect;
    final double centreX = widget.width * (index.isEven ? 0.37 : 0.63);
    final double centreY =
        height - widget.width * IslandSky._step * (index + 0.55);
    return Rect.fromCenter(
      center: Offset(centreX, centreY),
      width: w,
      height: math.min(h, widget.width * IslandSky._step),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double height = IslandSky.heightFor(
      widget.islands.length,
      widget.width,
    );
    final List<Rect> places = <Rect>[
      for (int i = 0; i < widget.islands.length; i++) _place(i, height),
    ];
    return SizedBox(
      width: widget.width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PathPainter(<Offset>[
                  Offset(widget.width / 2, height),
                  for (final Rect place in places) place.center,
                ], _float),
              ),
            ),
          ),
          for (int i = 0; i < widget.islands.length; i++)
            Positioned.fromRect(
              rect: places[i],
              child: _FloatingIsland(
                island: widget.islands[i],
                float: _float,
                inside: widget.animate ? _inside : null,
                phase: i * 0.37,
                onVisit: widget.onVisit,
              ),
            ),
        ],
      ),
    );
  }
}

class _FloatingIsland extends StatefulWidget {
  const _FloatingIsland({
    required this.island,
    required this.float,
    required this.inside,
    required this.phase,
    required this.onVisit,
  });

  final SkyIsland island;
  final Animation<double> float;
  final Animation<double>? inside;
  final double phase;
  final ValueChanged<StoryWorld> onVisit;

  @override
  State<_FloatingIsland> createState() => _FloatingIslandState();
}

class _FloatingIslandState extends State<_FloatingIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  void _touch() {
    final StoryWorld? world = widget.island.world;
    if (world == null) {
      _hop.forward(from: 0);
    } else {
      widget.onVisit(world);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: widget.island.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _touch,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[widget.float, _hop]),
          builder: (BuildContext context, Widget? child) {
            final double bob = math.sin(
              2 * math.pi * (widget.float.value + widget.phase),
            );
            final double hop = math.sin(math.pi * _hop.value);
            return Transform.translate(
              offset: Offset(0, 14 * bob - 26 * hop),
              child: Transform.rotate(
                angle:
                    0.025 *
                    math.cos(2 * math.pi * (widget.float.value + widget.phase)),
                child: child,
              ),
            );
          },
          child: RepaintBoundary(
            child: ExcludeSemantics(
              child: Center(
                child: AspectRatio(
                  aspectRatio: widget.island.aspect,
                  child: LivingPicture(
                    asset: widget.island.asset,
                    scene: widget.island.scene,
                    time: widget.inside,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Little glowing hearts leading from the map picture up from island to island,
/// with a soft pulse travelling upwards, among twinkling stars.
class _PathPainter extends CustomPainter {
  const _PathPainter(this.stops, this.time) : super(repaint: time);

  final List<Offset> stops;
  final Animation<double> time;

  static Path _heart(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy + r)
    ..cubicTo(
      c.dx - r * 1.7,
      c.dy - r * 0.1,
      c.dx - r * 0.8,
      c.dy - r * 1.4,
      c.dx,
      c.dy - r * 0.45,
    )
    ..cubicTo(
      c.dx + r * 0.8,
      c.dy - r * 1.4,
      c.dx + r * 1.7,
      c.dy - r * 0.1,
      c.dx,
      c.dy + r,
    )
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint glow = Paint()
      ..color = const Color(0x99FF9BE8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final Paint core = Paint()..color = const Color(0xFFFFD6F5);
    final double radius = size.width * 0.016;
    _paintStars(canvas, size);
    for (int i = 0; i + 1 < stops.length; i++) {
      final Offset a = stops[i];
      final Offset b = stops[i + 1];
      final double bend = (i.isEven ? -1 : 1) * size.width * 0.18;
      final Offset c = Offset((a.dx + b.dx) / 2 + bend, (a.dy + b.dy) / 2);
      for (int step = 1; step < 12; step++) {
        final double t = step / 12;
        final Offset p =
            a * ((1 - t) * (1 - t)) + c * (2 * (1 - t) * t) + b * (t * t);
        // The pulse runs from one heart to the next.
        final double pulse = math.max(
          0,
          math.sin(2 * math.pi * (time.value * 2 - (i * 11 + step) / 9)),
        );
        final Path heart = _heart(p, radius * (1 + 0.45 * pulse));
        canvas.drawPath(heart, glow);
        canvas.drawPath(heart, core);
      }
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    // The same places every time; only their light changes.
    final math.Random random = math.Random(7);
    final Paint star = Paint();
    final int count = (size.height / size.width * 22).round();
    for (int i = 0; i < count; i++) {
      final Offset at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final double radius = 1.2 + random.nextDouble() * 2.2;
      final double light =
          0.5 +
          0.5 * math.sin(2 * math.pi * (time.value + random.nextDouble()));
      star.color = Color.fromRGBO(255, 244, 214, 0.15 + 0.75 * light);
      canvas.drawCircle(at, radius, star);
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.stops.length != stops.length;
}
