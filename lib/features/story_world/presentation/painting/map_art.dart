import 'dart:ui';

import '../../domain/story_world.dart';
import 'living_scene.dart';
import 'map_scenes.dart';

/// A map picture and where things are on it.
///
/// The map page is the last picture of the opening film, so every film edition
/// brings its own picture. All rectangles and points are fractions of the
/// picture (left, top, right, bottom / x, y). The picture is scenery:
/// everything a child can touch is a real widget placed over these areas.
class MapArt {
  const MapArt({
    required this.asset,
    required this.islands,
    required this.memories,
    this.scene,
  });

  final String asset;

  /// What moves in the picture.
  final LivingScene? scene;
  final Map<StoryWorld, Rect> islands;
  final Map<StoryId, Offset> memories;

  /// Where a story's memory appears on this picture, if the story belongs to
  /// one of its islands.
  Offset? memoryOf(StoryId story) => memories[story];

  /// The earlier film's last picture (Lila waving under the floating islands).
  static const MapArt classic = MapArt(
    asset: 'assets/scenes/world_map_film.png',
    islands: <StoryWorld, Rect>{
      StoryWorld.discoverBeauty: Rect.fromLTRB(0.03, 0.10, 0.40, 0.33),
      StoryWorld.kindness: Rect.fromLTRB(0.54, 0.26, 0.92, 0.49),
      StoryWorld.dailyBeauties: Rect.fromLTRB(0.0, 0.43, 0.27, 0.67),
      StoryWorld.prayerGarden: Rect.fromLTRB(0.57, 0.55, 0.99, 0.82),
    },
    memories: <StoryId, Offset>{
      StoryId.seedAndFlower: Offset(0.12, 0.31),
      StoryId.kite: Offset(0.87, 0.46),
      StoryId.ball: Offset(0.60, 0.46),
      StoryId.picnic: Offset(0.1, 0.64),
      StoryId.ezan: Offset(0.64, 0.8),
      StoryId.ablution: Offset(0.78, 0.81),
      StoryId.prayer: Offset(0.92, 0.79),
    },
  );

  /// The last picture of the film "Lilanın Renkli Dünyası": the picnic island,
  /// the playground island, the mosque island and the flower garden, Lila on the
  /// stone path below them.
  static const MapArt lilaWorld = MapArt(
    asset: 'assets/scenes/world_map_lila.png',
    scene: MapScenes.lilaWorld,
    islands: <StoryWorld, Rect>{
      StoryWorld.discoverBeauty: Rect.fromLTRB(0.53, 0.43, 0.98, 0.73),
      StoryWorld.kindness: Rect.fromLTRB(0.55, 0.17, 0.98, 0.42),
      StoryWorld.dailyBeauties: Rect.fromLTRB(0.03, 0.05, 0.45, 0.38),
      StoryWorld.prayerGarden: Rect.fromLTRB(0.02, 0.43, 0.43, 0.74),
    },
    memories: <StoryId, Offset>{
      StoryId.seedAndFlower: Offset(0.90, 0.68),
      StoryId.kite: Offset(0.90, 0.38),
      StoryId.ball: Offset(0.64, 0.38),
      StoryId.picnic: Offset(0.10, 0.34),
      StoryId.ezan: Offset(0.10, 0.70),
      StoryId.ablution: Offset(0.23, 0.72),
      StoryId.prayer: Offset(0.36, 0.70),
    },
  );
}
