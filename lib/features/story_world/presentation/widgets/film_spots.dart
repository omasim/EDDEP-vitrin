import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/story_step.dart';
import '../state/story_player_state.dart';

/// The invitation to touch things in the film itself. A marked spot has a soft
/// breathing ring, brighter when a hint points to it; others are invisible.
/// A pulled spot is held and drawn along: its ring follows the finger.
class FilmSpots extends StatelessWidget {
  const FilmSpots({
    super.key,
    required this.dock,
    required this.cycle,
    required this.moving,
    required this.onPick,
  });

  /// Size of the film picture the spots are measured on.
  static const Size picture = Size(720, 1280);

  /// Smallest touch circle, for small windows.
  static const double _smallest = 80;

  final StoryDock dock;
  final Animation<double> cycle;
  final bool moving;
  final void Function(String optionId) onPick;

  /// Where [spot] is on a film that covers [box] (as [BoxFit.cover] does).
  static Rect rectOf(FilmSpot spot, Size box) {
    final double scale = math.max(
      box.width / picture.width,
      box.height / picture.height,
    );
    final Offset corner = Offset(
      (box.width - picture.width * scale) / 2,
      (box.height - picture.height * scale) / 2,
    );
    final Offset centre =
        corner +
        Offset(spot.x * picture.width, spot.y * picture.height) * scale;
    final double side = math.max(
      _smallest,
      spot.radius * picture.width * scale * 2,
    );
    return Rect.fromCenter(center: centre, width: side, height: side);
  }

  /// How far a held thing has to be pulled on a film covering [box].
  static double pullOf(Size box) => math.max(60, box.width * 0.18);

  @override
  Widget build(BuildContext context) {
    // While the story answers a touch there is nothing to invite to.
    if (!dock.enabled) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        return Stack(
          children: <Widget>[
            for (final StoryOption option in dock.options)
              if (option.spot case final FilmSpot spot)
                Positioned.fromRect(
                  rect: rectOf(spot, box.biggest),
                  child: spot.pulled
                      ? _PullSpot(
                          key: ValueKey<String>(option.id),
                          label: option.label,
                          distance: pullOf(box.biggest),
                          cycle: cycle,
                          moving: moving,
                          hinted: dock.hintOption == option.id,
                          onPulled: () => onPick(option.id),
                        )
                      : _touchSpot(option, spot),
                ),
          ],
        );
      },
    );
  }

  Widget _touchSpot(StoryOption option, FilmSpot spot) {
    return Semantics(
      container: true,
      button: true,
      label: option.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(option.id),
        child: !spot.marked
            ? const SizedBox.expand()
            : RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _RingPainter(
                    cycle: cycle,
                    moving: moving,
                    hinted: dock.hintOption == option.id,
                  ),
                ),
              ),
      ),
    );
  }
}

/// A thing to take hold of and pull, in any direction. A soft light glides
/// downwards to show the movement; a touch alone does nothing.
class _PullSpot extends StatefulWidget {
  const _PullSpot({
    super.key,
    required this.label,
    required this.distance,
    required this.cycle,
    required this.moving,
    required this.hinted,
    required this.onPulled,
  });

  final String label;
  final double distance;
  final Animation<double> cycle;
  final bool moving;
  final bool hinted;
  final VoidCallback onPulled;

  @override
  State<_PullSpot> createState() => _PullSpotState();
}

class _PullSpotState extends State<_PullSpot> {
  Offset _from = Offset.zero;
  Offset _pull = Offset.zero;
  bool _held = false;
  bool _done = false;

  void _move(Offset to) {
    if (_done) return;
    final Offset pull = to - _from;
    setState(() => _pull = pull);
    if (pull.distance >= widget.distance) {
      _done = true;
      widget.onPulled();
    }
  }

  void _letGo() {
    setState(() {
      _held = false;
      _done = false;
      _pull = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      // A screen reader cannot pull: its activation is enough.
      onTap: widget.onPulled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onPanDown: (DragDownDetails details) {
          _from = details.localPosition;
          setState(() => _held = true);
        },
        onPanUpdate: (DragUpdateDetails details) =>
            _move(details.localPosition),
        onPanEnd: (_) => _letGo(),
        onPanCancel: _letGo,
        child: TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: _pull),
          // Follows the finger at once, floats back calmly.
          duration: _held ? Duration.zero : const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (BuildContext context, Offset pull, Widget? child) =>
              Transform.translate(offset: pull, child: child),
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _RingPainter(
                cycle: widget.cycle,
                moving: widget.moving,
                hinted: widget.hinted || _held,
                guide: _held ? 0 : widget.distance,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.cycle,
    required this.moving,
    required this.hinted,
    this.guide = 0,
  }) : super(repaint: cycle);

  final Animation<double> cycle;
  final bool moving;
  final bool hinted;

  /// Length of the light that shows which way to pull; 0 draws none.
  final double guide;

  @override
  void paint(Canvas canvas, Size size) {
    // One calm breath per turn of the loop.
    final double breath = moving
        ? 0.5 - 0.5 * math.cos(cycle.value * 2 * math.pi)
        : 0.5;
    final Offset centre = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 * (0.88 + 0.08 * breath);
    final double strength = (hinted ? 0.85 : 0.35) + 0.15 * breath;
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = hinted ? 14 : 8
        ..color = const Color(0xFFFFE08A).withValues(alpha: strength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white.withValues(alpha: strength),
    );
    if (guide > 0) _paintGuide(canvas, centre);
  }

  /// A drop of light that leaves the middle, glides down and fades.
  void _paintGuide(Canvas canvas, Offset centre) {
    final double turn = moving ? (cycle.value * 3) % 1 : 0.5;
    final double glide = Curves.easeInOut.transform(turn);
    final double fade = math.sin(turn * math.pi).clamp(0.0, 1.0);
    for (int i = 0; i < 3; i++) {
      final double along = math.max(0, glide - i * 0.12);
      canvas.drawCircle(
        centre + Offset(0, guide * along),
        14.0 - i * 3,
        Paint()
          ..color = Colors.white.withValues(alpha: fade * (0.9 - i * 0.3))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.moving != moving || old.hinted != hinted || old.guide != guide;
}
