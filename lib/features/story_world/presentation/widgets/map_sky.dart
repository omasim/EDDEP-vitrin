import 'package:flutter/material.dart';

import '../../../../shared/widgets/art_stage.dart';
import '../painting/world_art.dart';

/// The map page's own sky colours, used around a 9:16 film so that the screen
/// already looks like the map page the film turns into (no colour change).
class MapSky extends StatelessWidget {
  const MapSky({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: WorldArt.mapEdges,
          stops: ArtStage.edgeStops,
        ),
      ),
    );
  }
}
