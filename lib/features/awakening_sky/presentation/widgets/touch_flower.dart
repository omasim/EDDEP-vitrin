import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/big_flower_painter.dart';

/// The big flower the child is invited to touch. It grows in when [visible]
/// becomes true and answers each touch with a calm bloom.
class TouchFlower extends StatefulWidget {
  const TouchFlower({
    super.key,
    required this.headDiameter,
    required this.height,
    required this.visible,
    required this.appearDuration,
    required this.cycle,
    required this.moving,
    required this.onTouch,
  });

  final double headDiameter;

  /// Full height, from the top of the head area down to the bottom edge.
  final double height;
  final bool visible;
  final Duration appearDuration;
  final Animation<double> cycle;
  final bool moving;
  final VoidCallback onTouch;

  @override
  State<TouchFlower> createState() => _TouchFlowerState();
}

class _TouchFlowerState extends State<TouchFlower>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bloom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  void _handleTap() {
    if (!widget.visible) return;
    _bloom.forward(from: 0);
    widget.onTouch();
  }

  @override
  void dispose() {
    _bloom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = widget.headDiameter * 1.9;
    return IgnorePointer(
      ignoring: !widget.visible,
      child: Semantics(
        button: true,
        label: 'Çiçek',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTap,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: widget.visible ? 1 : 0),
            duration: widget.appearDuration,
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double appear, Widget? child) {
              return Opacity(
                opacity: appear,
                child: Transform.scale(
                  scale: 0.3 + 0.7 * appear,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              );
            },
            child: AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[widget.cycle, _bloom]),
              builder: (BuildContext context, Widget? _) {
                final double sway = widget.moving
                    ? math.sin(2 * math.pi * widget.cycle.value * 8) * 0.12
                    : 0;
                return CustomPaint(
                  size: Size(width, widget.height),
                  painter: BigFlowerPainter(
                    headDiameter: widget.headDiameter,
                    sway: sway,
                    bloom: _bloom.value,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
