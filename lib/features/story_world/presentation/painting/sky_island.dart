import '../../domain/story_world.dart';
import 'living_scene.dart';
import 'map_scenes.dart';

/// An island floating in the sky above the map picture. Every island is its own
/// transparent picture, so the child sees them move as the finger moves the sky.
/// There are no locks or levels: every island can be reached and touched.
class SkyIsland {
  const SkyIsland({
    required this.asset,
    required this.label,
    required this.aspect,
    this.world,
    this.scene,
  });

  /// What moves inside the island.
  final LivingScene? scene;

  final String asset;

  /// Screen-reader name; the interface itself shows no text.
  final String label;

  /// Width / height of the picture.
  final double aspect;

  /// The world a touch leads to. Without one (its stories do not exist yet)
  /// the island only gives a happy little hop.
  final StoryWorld? world;

  /// From the bottom up, in the order Lila's balloon passes them in the opening
  /// film.
  static const List<SkyIsland> all = <SkyIsland>[
    SkyIsland(
      asset: 'assets/islands/stars.png',
      scene: MapScenes.stars,
      label: 'Yıldız adası',
      aspect: 594 / 825,
    ),
    SkyIsland(
      asset: 'assets/islands/sea.png',
      scene: MapScenes.sea,
      label: 'Deniz feneri adası',
      aspect: 968 / 1105,
    ),
    SkyIsland(
      asset: 'assets/islands/snow.png',
      scene: MapScenes.snow,
      label: 'Kar evi adası',
      aspect: 774 / 785,
    ),
    SkyIsland(
      asset: 'assets/islands/music.png',
      scene: MapScenes.music,
      label: 'Davul adası',
      aspect: 536 / 841,
    ),
    SkyIsland(
      asset: 'assets/islands/candy.png',
      scene: MapScenes.candy,
      label: 'Şeker adası',
      aspect: 687 / 834,
    ),
    SkyIsland(
      asset: 'assets/islands/planets.png',
      scene: MapScenes.planets,
      label: 'Güneş ve gezegenler adası',
      aspect: 711 / 603,
    ),
  ];
}
