import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../awakening_sky/presentation/widgets/lila_character.dart';
import '../painting/balloon_painter.dart';

/// Lila riding a small hot-air balloon. Only her upper body shows above the
/// basket. She waves while [speaking] and sways gently with the breeze.
class LilaBalloon extends StatelessWidget {
  const LilaBalloon({
    super.key,
    required this.height,
    required this.cycle,
    required this.moving,
    required this.speaking,
    this.celebrations = 0,
  });

  final double height;
  final Animation<double> cycle;
  final bool moving;
  final bool speaking;
  final int celebrations;

  double get width => height * 0.66;

  @override
  Widget build(BuildContext context) {
    final double lilaHeight = height * BalloonGeometry.lilaHeight;
    final double lilaTop =
        height * BalloonGeometry.basketTop -
        lilaHeight * BalloonGeometry.lilaVisibleFraction;

    return AnimatedBuilder(
      animation: cycle,
      builder: (BuildContext context, Widget? child) {
        final double sway = moving
            ? math.sin(2 * math.pi * cycle.value * 2) * 0.035
            : 0;
        return Transform.rotate(
          angle: sway,
          alignment: const Alignment(0, -0.5),
          child: child,
        );
      },
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            const Positioned.fill(
              child: CustomPaint(painter: BalloonEnvelopePainter()),
            ),
            Positioned(
              left: (width - LilaCharacter.widthFor(lilaHeight)) / 2,
              top: lilaTop,
              child: LilaCharacter(
                height: lilaHeight,
                cycle: cycle,
                moving: moving,
                greeting: speaking,
                speaking: speaking,
                celebrations: celebrations,
              ),
            ),
            const Positioned.fill(
              child: CustomPaint(painter: BalloonBasketPainter()),
            ),
          ],
        ),
      ),
    );
  }
}
