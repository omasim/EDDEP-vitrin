import 'package:eddep/features/awakening_sky/presentation/providers/awakening_sky_providers.dart';
import 'package:eddep/features/story_world/data/shared_preferences_story_memory_repository.dart';
import 'package:eddep/features/story_world/data/video_player_story_clip_service.dart';
import 'package:eddep/features/story_world/domain/story.dart';
import 'package:eddep/features/story_world/domain/story_scripts.dart';
import 'package:eddep/features/story_world/domain/story_step.dart';
import 'package:eddep/features/story_world/domain/story_world.dart';
import 'package:eddep/features/story_world/presentation/providers/story_providers.dart';
import 'package:eddep/features/story_world/presentation/screens/story_player_screen.dart';
import 'package:eddep/features/story_world/presentation/state/story_player_state.dart';
import 'package:eddep/features/story_world/presentation/widgets/story_stage_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_story_audio.dart';
import '../../support/fake_story_clips.dart';
import '../../support/scene_fakes.dart';

const StoryRun _run = StoryRun(StoryId.ball);

/// Every clip the ball game can play, from all chapters and choices.
Set<String> _clipNames() {
  final Set<String> names = <String>{};
  void walk(List<StoryStep> steps) {
    for (final StoryStep step in steps) {
      if (step is PlayClip) names.add(step.name);
      if (step is Ask) step.reactions.values.forEach(walk);
    }
  }

  for (final StoryChapter chapter in StoryScripts.ball.chapters) {
    walk(chapter.steps);
  }
  return names;
}

Future<(FakeStoryClips, ProviderContainer Function())> _open(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(540, 960);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeStoryClips clips = FakeStoryClips(available: _clipNames());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        speechServiceProvider.overrideWithValue(FakeSpeech()),
        sceneAudioServiceProvider.overrideWithValue(FakeAudio()),
        storyAudioServiceProvider.overrideWithValue(FakeStoryAudio()),
        storyClipServiceProvider.overrideWithValue(clips),
        storyMemoryRepositoryProvider.overrideWithValue(
          InMemoryStoryMemoryRepository(),
        ),
      ],
      child: const MaterialApp(home: StoryPlayerScreen(run: _run)),
    ),
  );
  await tester.pump();
  return (
    clips,
    () => ProviderScope.containerOf(
      tester.element(find.byType(StoryPlayerScreen)),
    ),
  );
}

Future<void> _until(WidgetTester tester, bool Function() condition) async {
  for (int i = 0; i < 2400; i++) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Timed out');
}

void main() {
  test('the playground island plays the ball game', () {
    expect(StoryScripts.directStoryOf(StoryWorld.kindness), StoryId.ball);
  });

  test('every clip of the ball game is a part of the bundled film', () {
    for (final String name in _clipNames()) {
      final ClipSpec? spec = VideoPlayerStoryClipService.specs[name];
      expect(spec, isNotNull, reason: name);
      expect(spec!.sound, isTrue, reason: name);
      expect(spec.end! > spec.start, isTrue, reason: name);
    }
  });

  testWidgets('a screen a little wider than the film has no side strips', (
    tester,
  ) async {
    await _open(tester);
    tester.view.physicalSize = const Size(600, 1000);
    await tester.pump();

    final Rect film = tester.getRect(find.byType(StoryStageView));
    expect(film.left, 0);
    expect(film.width, 600);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('red, blue, yellow; another ball only asks again', (
    tester,
  ) async {
    final (FakeStoryClips clips, ProviderContainer Function() container) =
        await _open(tester);
    StoryPlayerState state() => container().read(storyPlayerProvider(_run));

    Future<void> touch(String ask, String label) async {
      await _until(
        tester,
        () => state().dock?.id == ask && state().dock!.enabled,
      );
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pump(const Duration(milliseconds: 100));
    }

    await touch('red', 'Sarı top');
    await touch('red', 'Kırmızı top');
    await touch('blue', 'Sarı top');
    await touch('blue', 'Mavi top');
    await touch('yellow', 'Sarı top');
    await _until(tester, () => state().finished);

    expect(clips.played, <String>[
      'park_intro',
      'park_again',
      'park_red',
      'park_askBlue',
      'park_blue',
      'park_yellow',
      'park_play',
    ]);
    expect(container().read(storyMemoryProvider), contains(StoryId.ball));

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
