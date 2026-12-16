import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../domain/world.dart';
import 'island_art.dart';

/// A floating island the child can touch. The whole island rectangle is the
/// touch target; it bobs gently and swells a little once chosen.
class IslandButton extends StatelessWidget {
  const IslandButton({
    super.key,
    required this.world,
    required this.rect,
    required this.cycle,
    required this.moving,
    required this.bobPhase,
    required this.selected,
    required this.onTap,
  });

  final World world;
  final Rect rect;
  final Animation<double> cycle;
  final bool moving;

  /// Offsets this island's bobbing from the others.
  final double bobPhase;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        button: true,
        label: world.title,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedBuilder(
            animation: cycle,
            builder: (BuildContext context, Widget? child) {
              final double bob = moving
                  ? math.sin(2 * math.pi * (cycle.value * 2 + bobPhase)) *
                        rect.height *
                        0.02
                  : 0;
              return Transform.translate(offset: Offset(0, bob), child: child);
            },
            child: AnimatedScale(
              scale: selected ? 1.05 : 1,
              duration: moving
                  ? const Duration(milliseconds: 500)
                  : Duration.zero,
              curve: Curves.easeOut,
              child: IslandArt(world: world, cycle: cycle, moving: moving),
            ),
          ),
        ),
      ),
    );
  }
}
