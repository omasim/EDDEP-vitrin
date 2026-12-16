import 'package:flutter/material.dart';

import '../../domain/story_step.dart';
import '../painting/story_icon.dart';

/// A large picture the child can touch. Touching a picture can never be wrong:
/// a hint only makes it glow.
class StoryOptionButton extends StatelessWidget {
  const StoryOptionButton({
    super.key,
    required this.option,
    required this.size,
    required this.used,
    required this.hinted,
    required this.enabled,
    required this.moving,
    required this.onTap,
  });

  final StoryOption option;
  final double size;
  final bool used;
  final bool hinted;
  final bool enabled;
  final bool moving;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Duration blend = moving
        ? const Duration(milliseconds: 400)
        : Duration.zero;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled && !used,
      label: option.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled && !used ? onTap : null,
        child: AnimatedScale(
          scale: hinted ? 1.08 : 1,
          duration: blend,
          curve: Curves.easeInOut,
          child: AnimatedOpacity(
            opacity: used ? 0.45 : 1,
            duration: blend,
            child: Container(
              width: size,
              height: size,
              padding: EdgeInsets.all(size * 0.1),
              decoration: BoxDecoration(
                color: const Color(0xEEFFFFFF),
                borderRadius: BorderRadius.circular(size * 0.26),
                border: Border.all(
                  color: hinted
                      ? const Color(0xFFFFD36B)
                      : const Color(0x00FFFFFF),
                  width: size * 0.04,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color:
                        (hinted
                                ? const Color(0xFFFFD36B)
                                : const Color(0xFF8E88C8))
                            .withValues(alpha: hinted ? 0.6 : 0.25),
                    blurRadius: size * (hinted ? 0.2 : 0.1),
                    offset: Offset(0, size * 0.03),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  StoryIcon(option.icon, size: size * 0.8),
                  if (used)
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: size * 0.3,
                        color: const Color(0xFF6FBF73),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
