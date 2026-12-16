import 'package:flutter/widgets.dart';

import '../../domain/nature_activity.dart';
import '../painting/activity_art_painter.dart';

/// A large picture card for one activity. Titles are spoken by Lila and
/// exposed to screen readers; the card itself shows only its picture.
class ActivityCard extends StatelessWidget {
  const ActivityCard({
    super.key,
    required this.activity,
    required this.size,
    required this.cycle,
    required this.moving,
    required this.selected,
    required this.speaking,
    required this.onTap,
  });

  final NatureActivity activity;
  final double size;
  final Animation<double> cycle;
  final bool moving;
  final bool selected;
  final bool speaking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool glowing = selected && speaking;
    return Semantics(
      button: true,
      selected: selected,
      label: activity.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedScale(
          scale: glowing ? 1.05 : 1,
          duration: moving ? const Duration(milliseconds: 500) : Duration.zero,
          curve: Curves.easeOut,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: cardColorFor(activity),
              borderRadius: BorderRadius.circular(size * 0.16),
              border: Border.all(
                color: selected
                    ? const Color(0xFFFFFFFF)
                    : const Color(0x00FFFFFF),
                width: size * 0.03,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: const Color(
                    0xFF8E88C8,
                  ).withValues(alpha: selected ? 0.35 : 0.16),
                  blurRadius: size * (glowing ? 0.14 : 0.08),
                  offset: Offset(0, size * 0.03),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.14),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: cycle,
                  builder: (BuildContext context, Widget? _) => CustomPaint(
                    size: Size.square(size),
                    painter: ActivityArtPainter(
                      activity: activity,
                      cycle: cycle.value,
                      moving: moving,
                    ),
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
