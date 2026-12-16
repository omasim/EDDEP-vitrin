import 'package:eddep/core/settings/app_settings.dart';
import 'package:eddep/core/settings/settings_providers.dart';
import 'package:eddep/core/settings/settings_repository.dart';
import 'package:eddep/features/awakening_sky/presentation/providers/awakening_sky_providers.dart';
import 'package:eddep/features/story_world/data/preferences_story_history_repository.dart';
import 'package:eddep/features/story_world/data/shared_preferences_story_memory_repository.dart';
import 'package:eddep/features/story_world/presentation/controllers/story_player_controller.dart';
import 'package:eddep/features/story_world/presentation/providers/story_providers.dart';
import 'package:eddep/features/story_world/presentation/screens/story_player_screen.dart';
import 'package:eddep/features/story_world/presentation/state/story_player_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_story_audio.dart';
import 'fake_story_clips.dart';
import 'scene_fakes.dart';

/// Opens a story on a phone-sized screen with fake voice and sound and lets a
/// test play it.
class StoryHarness {
  StoryHarness({
    required this.tester,
    required this.run,
    required this.speech,
    required this.audio,
    required this.recordings,
    required this.clips,
    required this.settings,
  });

  final WidgetTester tester;
  final StoryRun run;
  final FakeSpeech speech;
  final FakeAudio audio;
  final FakeStoryAudio recordings;
  final FakeStoryClips clips;
  final InMemorySettingsRepository settings;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(StoryPlayerScreen)));

  StoryPlayerState get state => container.read(storyPlayerProvider(run));
  StoryPlayerController get controller =>
      container.read(storyPlayerProvider(run).notifier);

  /// Changes a setting the way the parent area does.
  Future<void> changeSettings(AppSettings Function(AppSettings) change) =>
      container.read(appSettingsProvider.notifier).update(change);

  Future<void> advance(Duration total) async {
    const Duration step = Duration(milliseconds: 100);
    for (Duration t = Duration.zero; t < total; t += step) {
      await tester.pump(step);
    }
  }

  /// Advances time in frames until [condition] holds (or fails the test).
  Future<void> until(bool Function() condition, {int maxSeconds = 240}) async {
    for (int i = 0; i < maxSeconds * 10; i++) {
      if (condition()) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('Timed out. Scene: ${state.scene}, dock: ${state.dock?.id}');
  }

  Future<void> waitForDock(String id) =>
      until(() => state.dock?.id == id && state.dock!.enabled);
}

Future<StoryHarness> openStory(
  WidgetTester tester,
  StoryRun run, {
  AppSettings settings = const AppSettings(),
}) async {
  tester.view.physicalSize = const Size(540, 960);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeSpeech voice = FakeSpeech();
  final FakeAudio audio = FakeAudio();
  final FakeStoryAudio recordings = FakeStoryAudio();
  final FakeStoryClips clips = FakeStoryClips();
  final InMemorySettingsRepository repository = InMemorySettingsRepository(
    settings,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        speechServiceProvider.overrideWithValue(voice),
        sceneAudioServiceProvider.overrideWithValue(audio),
        storyAudioServiceProvider.overrideWithValue(recordings),
        storyClipServiceProvider.overrideWithValue(clips),
        storyMemoryRepositoryProvider.overrideWithValue(
          InMemoryStoryMemoryRepository(),
        ),
        storyHistoryRepositoryProvider.overrideWithValue(
          InMemoryStoryHistoryRepository(),
        ),
        settingsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(home: StoryPlayerScreen(run: run)),
    ),
  );
  await tester.pump();
  return StoryHarness(
    tester: tester,
    run: run,
    speech: voice,
    audio: audio,
    recordings: recordings,
    clips: clips,
    settings: repository,
  );
}
