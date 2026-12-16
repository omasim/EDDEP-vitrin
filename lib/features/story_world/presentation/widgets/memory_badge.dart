import 'package:flutter/material.dart';

import '../../domain/story_world.dart';
import '../painting/story_icon.dart';

/// Picture that stands for the memory of a finished story.
String memoryIconOf(StoryId story) => switch (story) {
  StoryId.seedAndFlower => 'flowerPink',
  StoryId.kite => 'kite',
  StoryId.picnic => 'basket',
  StoryId.ball => 'ball',
  StoryId.ezan => 'lantern',
  StoryId.ablution => 'drop',
  StoryId.prayer => 'mat',
};

/// A glowing round badge that shows a story's memory.
class MemoryBadge extends StatelessWidget {
  const MemoryBadge({
    super.key,
    required this.story,
    required this.size,
    this.earned = true,
  });

  final StoryId story;
  final double size;

  /// Memories not earned yet are shown faded.
  final bool earned;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1 : 0.35,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xEEFFFFFF),
          border: Border.all(
            color: const Color(0xFFFFE08A),
            width: size * 0.05,
          ),
          boxShadow: <BoxShadow>[
            if (earned)
              BoxShadow(
                color: const Color(0xFFFFE08A).withValues(alpha: 0.9),
                blurRadius: size * 0.35,
                spreadRadius: size * 0.04,
              ),
          ],
        ),
        child: StoryIcon(memoryIconOf(story), size: size * 0.72),
      ),
    );
  }
}
