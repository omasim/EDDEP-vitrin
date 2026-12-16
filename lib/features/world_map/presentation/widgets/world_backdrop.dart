import 'package:flutter/widgets.dart';

import '../painting/map_sky_painter.dart';

/// Full-size sky with slowly drifting clouds.
class WorldBackdrop extends StatelessWidget {
  const WorldBackdrop({
    super.key,
    required this.palette,
    required this.cycle,
    required this.moving,
  });

  final SkyPalette palette;
  final Animation<double> cycle;
  final bool moving;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: cycle,
        builder: (BuildContext context, Widget? _) => CustomPaint(
          size: Size.infinite,
          painter: MapSkyPainter(
            palette: palette,
            cycle: cycle.value,
            moving: moving,
          ),
        ),
      ),
    );
  }
}
