import 'package:flutter/material.dart';

import '../../world_map/domain/world.dart';
import '../../world_map/presentation/painting/map_sky_painter.dart';
import '../../world_map/presentation/widgets/world_stage.dart';

/// Güzel Davranışlar Dünyası. Its activities have not been defined yet, so the
/// world only shows its own landscape; no activity content is invented.
class GoodBehaviorWorldScreen extends StatelessWidget {
  const GoodBehaviorWorldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SkyPalette.warmDay.bottom,
      body: const WorldStage(world: World.kindnessWorld),
    );
  }
}
