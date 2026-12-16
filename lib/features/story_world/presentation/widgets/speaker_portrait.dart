import 'package:flutter/material.dart';

import '../../domain/story_world.dart';

/// The photographic portrait of whoever speaks. It swells gently while they
/// talk. Nothing is written: children who cannot read still see who speaks.
class SpeakerPortrait extends StatelessWidget {
  const SpeakerPortrait({
    super.key,
    required this.speaker,
    required this.speaking,
    required this.size,
    required this.moving,
  });

  final Speaker speaker;
  final bool speaking;
  final double size;
  final bool moving;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: speaking ? 1.1 : 1,
      duration: moving ? const Duration(milliseconds: 350) : Duration.zero,
      curve: Curves.easeInOut,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFFFFFFFF),
            width: size * 0.05,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color:
                  (speaking ? const Color(0xFFFFD36B) : const Color(0xFF8E88C8))
                      .withValues(alpha: speaking ? 0.7 : 0.3),
              blurRadius: size * (speaking ? 0.22 : 0.1),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/characters/${speaker.name}.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
