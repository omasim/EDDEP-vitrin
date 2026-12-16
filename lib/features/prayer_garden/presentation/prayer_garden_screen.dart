import 'package:flutter/material.dart';

import '../../world_map/domain/world.dart';
import '../../world_map/presentation/painting/map_sky_painter.dart';
import '../../world_map/presentation/widgets/world_stage.dart';

/// Dua Bahçesi. Its activities have not been defined yet, so the world only
/// shows its own quiet night garden; no activity content is invented.
class PrayerGardenScreen extends StatelessWidget {
  const PrayerGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SkyPalette.dusk.bottom,
      body: const WorldStage(world: World.prayerGarden),
    );
  }
}
