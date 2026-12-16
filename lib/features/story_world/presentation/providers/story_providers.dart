import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../awakening_sky/data/video_player_intro_playback.dart';
import '../../../awakening_sky/domain/services/intro_video_playback.dart';
import '../../data/audioplayers_story_audio_service.dart';
import '../../data/video_player_story_clip_service.dart';
import '../../../../core/settings/settings_providers.dart';
import '../../../../core/utils/clock.dart';
import '../../data/preferences_story_history_repository.dart';
import '../../data/shared_preferences_story_memory_repository.dart';
import '../../domain/services/story_audio_service.dart';
import '../../domain/services/story_clip_service.dart';
import '../../domain/story_completion.dart';
import '../../domain/story_history_repository.dart';
import '../../domain/story_memory_repository.dart';
import '../../domain/story_world.dart';
import '../controllers/story_player_controller.dart';
import '../painting/map_art.dart';
import '../painting/sky_island.dart';
import '../state/story_player_state.dart';

/// Where memories are stored. `main` overrides this with the persistent
/// store; the default keeps them for the current run only.
final storyMemoryRepositoryProvider = Provider<StoryMemoryRepository>(
  (Ref ref) => InMemoryStoryMemoryRepository(),
);

/// The picture the map page shows: the last picture of the opening film that
/// played (the opening sets it), the newest film's by default.
final mapArtProvider = NotifierProvider<MapArtNotifier, MapArt>(
  MapArtNotifier.new,
);

/// The islands in the sky above the map picture, from the bottom up. Override
/// in tests.
final skyIslandsProvider = Provider<List<SkyIsland>>((Ref ref) {
  return SkyIsland.all;
});

class MapArtNotifier extends Notifier<MapArt> {
  @override
  MapArt build() => MapArt.lilaWorld;

  void use(MapArt art) => state = art;
}

/// The memories the child has earned so far.
final storyMemoryProvider = NotifierProvider<StoryMemoryNotifier, Set<StoryId>>(
  StoryMemoryNotifier.new,
);

class StoryMemoryNotifier extends Notifier<Set<StoryId>> {
  @override
  Set<StoryId> build() => ref.watch(storyMemoryRepositoryProvider).load();

  /// Adds the memory of a finished story and keeps it for the next launch.
  Future<void> earn(StoryId story) async {
    if (state.contains(story)) return;
    state = <StoryId>{...state, story};
    await ref.read(storyMemoryRepositoryProvider).save(state);
  }
}

/// Recordings of songs and the call to prayer. Override in tests.
final storyAudioServiceProvider = Provider.autoDispose<StoryAudioService>((
  Ref ref,
) {
  final AudioplayersStoryAudioService service = AudioplayersStoryAudioService(
    songVolume: () => ref.read(appSettingsProvider).songVolume,
  );
  ref.listen<double>(
    appSettingsProvider.select((s) => s.songVolume),
    (double? previous, double next) => service.refreshVolume(),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Short animated film clips of the stories. Override in tests.
final storyClipServiceProvider = Provider.autoDispose<StoryClipService>((
  Ref ref,
) {
  final VideoPlayerStoryClipService service = VideoPlayerStoryClipService(
    // The film's voice is Lila's, so the parent's speech volume applies.
    volume: () => ref.read(appSettingsProvider).speechVolume,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// The opening journey film (flower touch, joy, forest run, floating
/// islands). Override in tests.
final journeyVideoPlaybackProvider = Provider.autoDispose<IntroVideoPlayback>((
  Ref ref,
) {
  final VideoPlayerIntroPlayback playback = VideoPlayerIntroPlayback(
    asset: 'assets/videos/opening/opening_journey.mp4',
  );
  ref.onDispose(playback.dispose);
  return playback;
});

/// One story run: its state and its timeline.
final storyPlayerProvider = NotifierProvider.autoDispose
    .family<StoryPlayerController, StoryPlayerState, StoryRun>(
      StoryPlayerController.new,
    );

/// Where the history of finished stories is stored. `main` overrides this
/// with the persistent store.
final storyHistoryRepositoryProvider = Provider<StoryHistoryRepository>(
  (Ref ref) => InMemoryStoryHistoryRepository(),
);

/// Every time a story was finished, oldest first.
final storyHistoryProvider =
    NotifierProvider<StoryHistoryNotifier, List<StoryCompletion>>(
      StoryHistoryNotifier.new,
    );

class StoryHistoryNotifier extends Notifier<List<StoryCompletion>> {
  static const int _limit = 500;

  @override
  List<StoryCompletion> build() =>
      ref.watch(storyHistoryRepositoryProvider).load();

  /// Adds a finished story to the history.
  Future<void> record(StoryId story) async {
    final DateTime now = ref.read(clockProvider)();
    final List<StoryCompletion> next = <StoryCompletion>[
      ...state,
      StoryCompletion(story, now),
    ];
    state = next.length > _limit ? next.sublist(next.length - _limit) : next;
    await ref.read(storyHistoryRepositoryProvider).save(state);
  }
}
