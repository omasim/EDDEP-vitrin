import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/world_map_controller.dart';

/// State and timeline of the world map.
final worldMapControllerProvider =
    NotifierProvider.autoDispose<WorldMapController, WorldMapState>(
      WorldMapController.new,
    );
