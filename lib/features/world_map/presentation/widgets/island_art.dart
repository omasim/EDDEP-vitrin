import 'package:flutter/widgets.dart';

import '../../domain/world.dart';
import '../painting/kindness_island_painter.dart';
import '../painting/map_sky_painter.dart';
import '../painting/nature_island_painter.dart';
import '../painting/prayer_island_painter.dart';

/// Sky palette that suits each world.
SkyPalette skyPaletteFor(World world) => switch (world) {
  World.natureWorld => SkyPalette.morning,
  World.kindnessWorld => SkyPalette.warmDay,
  World.prayerGarden => SkyPalette.dusk,
};

/// The animated illustration of one island, filling its parent.
class IslandArt extends StatelessWidget {
  const IslandArt({
    super.key,
    required this.world,
    required this.cycle,
    required this.moving,
  });

  final World world;
  final Animation<double> cycle;
  final bool moving;

  CustomPainter _painter() => switch (world) {
    World.natureWorld => NatureIslandPainter(
      cycle: cycle.value,
      moving: moving,
    ),
    World.kindnessWorld => KindnessIslandPainter(
      cycle: cycle.value,
      moving: moving,
    ),
    World.prayerGarden => PrayerIslandPainter(
      cycle: cycle.value,
      moving: moving,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: cycle,
        builder: (BuildContext context, Widget? _) =>
            CustomPaint(size: Size.infinite, painter: _painter()),
      ),
    );
  }
}
