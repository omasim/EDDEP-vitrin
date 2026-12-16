import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../../shared/widgets/calm_loop.dart';
import '../../domain/world.dart';
import 'island_art.dart';
import 'lila_balloon.dart';
import 'world_backdrop.dart';

/// The landing view of a world whose activities are not defined yet: its sky,
/// its island and Lila's balloon resting quietly above it. It shows no
/// invented content.
class WorldStage extends StatelessWidget {
  const WorldStage({super.key, required this.world});

  final World world;

  @override
  Widget build(BuildContext context) {
    return CalmLoop(
      builder: (BuildContext context, Animation<double> cycle, bool moving) {
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: WorldBackdrop(
                palette: skyPaletteFor(world),
                cycle: cycle,
                moving: moving,
              ),
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints box) {
                  final double islandW = math.min(
                    box.maxWidth * 0.92,
                    box.maxHeight * 1.2,
                  );
                  final double islandH = islandW / 1.55;
                  final Rect island = Rect.fromCenter(
                    center: Offset(box.maxWidth / 2, box.maxHeight * 0.6),
                    width: islandW,
                    height: islandH,
                  );
                  final double balloonH = math.min(
                    box.maxHeight * 0.3,
                    islandW * 0.5,
                  );
                  return Stack(
                    children: <Widget>[
                      Positioned.fromRect(
                        rect: island,
                        child: IslandArt(
                          world: world,
                          cycle: cycle,
                          moving: moving,
                        ),
                      ),
                      Positioned(
                        left:
                            box.maxWidth * 0.5 -
                            balloonH * 0.33 -
                            islandW * 0.3,
                        top: island.top - balloonH * 0.9,
                        child: LilaBalloon(
                          height: balloonH,
                          cycle: cycle,
                          moving: moving,
                          speaking: false,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
