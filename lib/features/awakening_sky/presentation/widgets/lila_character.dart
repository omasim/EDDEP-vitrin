import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/lila_artwork.dart';
import '../painting/lila_painter.dart';

/// Lila, animated: waves once [greeting] starts, opens her mouth while
/// [speaking] and hops happily each time [celebrations] increases.
///
/// With [moving] false (reduced motion) she keeps her still, smiling pose;
/// only the mouth shows a fixed open smile while she talks.
class LilaCharacter extends StatefulWidget {
  const LilaCharacter({
    super.key,
    required this.height,
    required this.cycle,
    required this.moving,
    required this.greeting,
    required this.speaking,
    required this.celebrations,
  });

  final double height;
  final Animation<double> cycle;
  final bool moving;
  final bool greeting;
  final bool speaking;
  final int celebrations;

  /// Width of the character box for a given [height].
  static double widthFor(double height) => height * LilaArtwork.aspectRatio;

  @override
  State<LilaCharacter> createState() => _LilaCharacterState();
}

class _LilaCharacterState extends State<LilaCharacter>
    with SingleTickerProviderStateMixin {
  static const double _waveSwing = 0.16; // radians at the shoulder

  final LilaArtwork _artwork = LilaArtwork();

  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didUpdateWidget(LilaCharacter old) {
    super.didUpdateWidget(old);
    if (widget.celebrations != old.celebrations && widget.moving) {
      _hop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _hop.dispose();
    _artwork.dispose();
    super.dispose();
  }

  double _mouthOpen() {
    if (!widget.speaking) return 0;
    if (!widget.moving) return 0.6;
    final double beat =
        0.5 + 0.5 * math.sin(2 * math.pi * widget.cycle.value * 60);
    return 0.1 + 0.9 * beat;
  }

  @override
  Widget build(BuildContext context) {
    final Duration blend = widget.moving
        ? const Duration(milliseconds: 900)
        : Duration.zero;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: widget.greeting ? 1 : 0),
      duration: blend,
      curve: Curves.easeInOut,
      builder: (BuildContext context, double wave, Widget? _) {
        return AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[widget.cycle, _hop]),
          builder: (BuildContext context, Widget? _) {
            final double lift =
                -math.sin(math.pi * _hop.value) * widget.height * 0.05;
            final double angle = widget.moving
                ? math.sin(2 * math.pi * widget.cycle.value * 16) *
                      _waveSwing *
                      wave
                : 0;
            return Transform.translate(
              offset: Offset(0, lift),
              child: CustomPaint(
                size: Size(
                  LilaCharacter.widthFor(widget.height),
                  widget.height,
                ),
                painter: LilaPainter(
                  artwork: _artwork,
                  waveAngle: angle,
                  mouthOpen: _mouthOpen(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
