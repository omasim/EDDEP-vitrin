import 'dart:ui';

import '../../domain/story_world.dart';

/// The bundled full-page illustrations and where things are on them.
///
/// All rectangles are fractions of the picture (left, top, right, bottom).
/// The pictures are scenery: everything a child can touch is a real widget
/// placed over these areas.
abstract final class WorldArt {
  /// The screen around the 9:16 picture (opening film and map) is a quiet,
  /// deep plum: it never competes with the film's changing light and does not
  /// change colour when the film hands over to the map. (The map picture itself
  /// and its areas are in `MapArt`.)
  static const List<Color> mapEdges = <Color>[
    Color(0xFF2E2845),
    Color(0xFF2B2542),
    Color(0xFF29233F),
    Color(0xFF27213C),
    Color(0xFF251F3A),
    Color(0xFF231E37),
    Color(0xFF211C35),
    Color(0xFF1F1A32),
  ];

  static String assetOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => 'assets/scenes/discover_beauty.png',
    StoryWorld.kindness => 'assets/scenes/kindness.png',
    StoryWorld.dailyBeauties => 'assets/scenes/daily_beauties.png',
    StoryWorld.prayerGarden => 'assets/scenes/prayer_garden.png',
  };

  static List<Color> edgesOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => const <Color>[
      Color(0xFF769983),
      Color(0xFF697680),
      Color(0xFF495E35),
      Color(0xFF5B5F3D),
      Color(0xFF52605C),
      Color(0xFF8FA37E),
      Color(0xFF5C713A),
      Color(0xFF706E24),
    ],
    StoryWorld.kindness => const <Color>[
      Color(0xFF815321),
      Color(0xFF9B6041),
      Color(0xFFA14E3E),
      Color(0xFFD4625D),
      Color(0xFFAD4325),
      Color(0xFF8A5928),
      Color(0xFF6F5A27),
      Color(0xFF5E5320),
    ],
    StoryWorld.dailyBeauties => const <Color>[
      Color(0xFF997C5E),
      Color(0xFF8E6020),
      Color(0xFF956F29),
      Color(0xFF7F4F22),
      Color(0xFF9A571E),
      Color(0xFFBA4E2A),
      Color(0xFF8C5F21),
      Color(0xFF713314),
    ],
    StoryWorld.prayerGarden => const <Color>[
      Color(0xFF4A4D6A),
      Color(0xFF795E67),
      Color(0xFF78726B),
      Color(0xFFA07354),
      Color(0xFF926E51),
      Color(0xFFCB8640),
      Color(0xFF623B1A),
      Color(0xFF6B3E59),
    ],
  };

  /// The home button painted in the corner of a world page.
  static Rect homeOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => const Rect.fromLTRB(0.035, 0.018, 0.14, 0.08),
    StoryWorld.kindness => const Rect.fromLTRB(0.025, 0.013, 0.15, 0.085),
    StoryWorld.dailyBeauties => const Rect.fromLTRB(0.03, 0.022, 0.145, 0.088),
    StoryWorld.prayerGarden => const Rect.fromLTRB(0.033, 0.02, 0.125, 0.076),
  };

  /// The round symbol painted in the opposite corner; it opens the memories.
  static Rect memoriesOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => const Rect.fromLTRB(
      0.865,
      0.016,
      0.965,
      0.064,
    ),
    StoryWorld.kindness => const Rect.fromLTRB(0.85, 0.012, 0.96, 0.09),
    StoryWorld.dailyBeauties => const Rect.fromLTRB(0.83, 0.02, 0.965, 0.092),
    StoryWorld.prayerGarden => const Rect.fromLTRB(0.87, 0.004, 0.975, 0.072),
  };

  /// The three big doors at the bottom of a world page, left to right.
  static List<Rect> portalsOf(StoryWorld world) => switch (world) {
    StoryWorld.discoverBeauty => const <Rect>[
      Rect.fromLTRB(0.027, 0.712, 0.319, 0.918),
      Rect.fromLTRB(0.356, 0.712, 0.648, 0.918),
      Rect.fromLTRB(0.68, 0.712, 0.972, 0.918),
    ],
    StoryWorld.kindness => const <Rect>[
      Rect.fromLTRB(0.011, 0.703, 0.335, 0.927),
      Rect.fromLTRB(0.345, 0.703, 0.648, 0.927),
      Rect.fromLTRB(0.669, 0.703, 0.988, 0.927),
    ],
    StoryWorld.dailyBeauties => const <Rect>[
      Rect.fromLTRB(0.016, 0.727, 0.335, 0.924),
      Rect.fromLTRB(0.345, 0.727, 0.659, 0.924),
      Rect.fromLTRB(0.669, 0.727, 0.988, 0.924),
    ],
    StoryWorld.prayerGarden => const <Rect>[
      Rect.fromLTRB(0.005, 0.658, 0.34, 0.894),
      Rect.fromLTRB(0.345, 0.658, 0.659, 0.894),
      Rect.fromLTRB(0.664, 0.658, 0.988, 0.894),
    ],
  };
}
