import '../../features/story_world/domain/story_world.dart';
import '../../features/story_world/presentation/state/story_player_state.dart';
import '../../features/world_map/domain/world.dart';

/// Route locations of the app.
abstract final class AppRoutes {
  /// The app's opening: the filmed "Uyanan Gökyüzü" scene.
  static const String opening = '/';

  /// The map of four worlds above the clouds.
  static const String map = '/map';

  /// The map reached from the opening: the opening journey film plays
  /// (flower touch, joy, the forest run, the floating islands) before the
  /// worlds are offered.
  static const String mapJourney = '/map?journey=1';

  /// The page of one world with its story doors.
  static String worldPage(StoryWorld world) => '/map/world/${world.name}';

  /// One story of a world, started from [run]'s chapter.
  static String storyLocation(StoryRun run) =>
      '${worldPage(run.story.world)}/story/${run.story.name}?chapter=${run.chapter}';

  /// The parent area: settings and history. Reached only from a small symbol
  /// on the map, after a long press and an adult check.
  static const String parent = '/parent';
  static const String parentHistory = '/parent/history';

  /// The earlier three-island map with its activity cards. Kept intact but no
  /// longer part of the flow.
  static const String classicMap = '/classic-map';
  static const String classicNatureWorld = '/classic-map/world/nature';
  static const String classicKindnessWorld = '/classic-map/world/good-behavior';
  static const String classicPrayerGarden = '/classic-map/world/prayer-garden';

  /// The earlier "Awakening Sky" scene drawn in code. Kept intact; it is also
  /// the fallback when the film cannot play.
  static const String awakeningSky = '/awakening-sky';

  static String classicLocationOf(World world) => switch (world) {
    World.natureWorld => classicNatureWorld,
    World.kindnessWorld => classicKindnessWorld,
    World.prayerGarden => classicPrayerGarden,
  };
}
