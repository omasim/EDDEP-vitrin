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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_story_audio.dart';
import '../../support/fake_story_clips.dart';
import '../../support/scene_fakes.dart';

/// Every clip the picnic can play, from all chapters and choices.
Set<String> _clipNames() {
  final Set<String> names = <String>{};
  void walk(List<StoryStep> steps) {
    for (final StoryStep step in steps) {
      if (step is PlayClip) names.add(step.name);
      if (step is Ask) step.reactions.values.forEach(walk);
    }
  }

  for (final StoryChapter chapter in StoryScripts.picnic.chapters) {
    walk(chapter.steps);
  }
  return names;
}

class _Game {
  _Game(this.tester, this.run, this.clips, this.speech);

  final WidgetTester tester;
  final StoryRun run;
  final FakeStoryClips clips;
  final FakeSpeech speech;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(StoryPlayerScreen)));

  StoryPlayerState get state => container.read(storyPlayerProvider(run));

  Future<void> until(bool Function() condition) async {
    for (int i = 0; i < 2400; i++) {
      if (condition()) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('Timed out. Dock: ${state.dock?.id}, played: ${clips.played}');
  }

  /// Touches the thing named [label] in the film once [ask] is open.
  Future<void> touch(String ask, String label) async {
    await until(() => state.dock?.id == ask && state.dock!.enabled);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(label));
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Takes hold of the thing named [label] once [ask] is open and pulls it.
  Future<void> pull(String ask, String label) async {
    await until(() => state.dock?.id == ask && state.dock!.enabled);
    await tester.pump();
    await tester.drag(find.bySemanticsLabel(label), const Offset(0, 160));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }
}

Future<_Game> _open(
  WidgetTester tester, {
  StoryRun run = const StoryRun(StoryId.picnic),
}) async {
  tester.view.physicalSize = const Size(540, 960);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final FakeStoryClips clips = FakeStoryClips(available: _clipNames());
  final FakeSpeech speech = FakeSpeech();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        speechServiceProvider.overrideWithValue(speech),
        sceneAudioServiceProvider.overrideWithValue(FakeAudio()),
        storyAudioServiceProvider.overrideWithValue(FakeStoryAudio()),
        storyClipServiceProvider.overrideWithValue(clips),
        storyMemoryRepositoryProvider.overrideWithValue(
          InMemoryStoryMemoryRepository(),
        ),
      ],
      child: MaterialApp(home: StoryPlayerScreen(run: run)),
    ),
  );
  await tester.pump();
  return _Game(tester, run, clips, speech);
}

void main() {
  test('every clip of the picnic is a part of the bundled film', () {
    for (final String name in _clipNames()) {
      final ClipSpec? spec = VideoPlayerStoryClipService.specs[name];
      expect(spec, isNotNull, reason: name);
      expect(spec!.sound, isTrue, reason: name);
      expect(spec.end! > spec.start, isTrue, reason: name);
    }
  });

  testWidgets('apple, pear, orange, blanket: the film goes straight on', (
    tester,
  ) async {
    final _Game game = await _open(tester);

    await game.touch('apple', 'Kırmızı elma');
    await game.touch('pear', 'Sarı armut');
    await game.touch('orange', 'Portakal');
    await game.pull('cloth', 'Örtü');
    await game.until(() => game.state.finished);
    await tester.pump(const Duration(seconds: 2));

    expect(game.clips.played, <String>[
      'picnic_intro',
      'picnic_apple',
      'picnic_pear',
      'picnic_allIn',
      'picnic_walk',
      'picnic_spread',
      'picnic_meal',
      'picnic_tidy',
    ]);
    expect(game.speech.lines, isEmpty, reason: 'the film speaks by itself');
    expect(game.container.read(storyMemoryProvider), contains(StoryId.picnic));
    expect(find.bySemanticsLabel('Haritaya dön'), findsOneWidget);
    expect(find.bySemanticsLabel('Hikâyeyi tekrar oynat'), findsOneWidget);
    expect(find.bySemanticsLabel('Sonraki hikâye'), findsOneWidget);

    await game.close();
  });

  testWidgets('another fruit only plays its trick and Lila asks again', (
    tester,
  ) async {
    final _Game game = await _open(tester);

    await game.touch('apple', 'Sarı armut');
    await game.touch('apple', 'Portakal');
    expect(game.clips.played, <String>[
      'picnic_intro',
      'picnic_pearDance',
      'picnic_orange',
      'picnic_orangeBack',
    ]);

    await game.touch('apple', 'Kırmızı elma');
    await game.touch('pear', 'Portakal');
    await game.until(() => game.state.dock?.enabled ?? false);
    expect(game.state.dock!.id, 'pear');
    expect(game.clips.played.sublist(4), <String>[
      'picnic_apple',
      'picnic_orangeHide',
    ]);
    await tester.pump();
    expect(find.bySemanticsLabel('Kırmızı elma'), findsNothing);

    await game.close();
  });

  testWidgets('the blanket is pulled: a touch alone does not spread it', (
    tester,
  ) async {
    final _Game game = await _open(tester);
    await game.touch('apple', 'Kırmızı elma');
    await game.touch('pear', 'Sarı armut');
    await game.touch('orange', 'Portakal');

    await game.touch('cloth', 'Örtü');
    await tester.drag(find.bySemanticsLabel('Örtü'), const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 500));
    expect(game.clips.played, isNot(contains('picnic_spread')));

    await game.pull('cloth', 'Örtü');
    expect(game.clips.played, contains('picnic_spread'));

    await game.close();
  });

  testWidgets('without a touch Lila waits, then carries on herself', (
    tester,
  ) async {
    final _Game game = await _open(tester);

    await game.until(() => game.state.finished);

    expect(game.clips.played, isNot(contains('picnic_pearDance')));
    expect(game.clips.played, isNot(contains('picnic_orange')));
    expect(game.clips.played.last, 'picnic_tidy');
    expect(game.speech.lines, isEmpty);

    await game.close();
  });

  testWidgets('the last door starts at the tidying', (tester) async {
    final _Game game = await _open(
      tester,
      run: const StoryRun(StoryId.picnic, chapter: 2),
    );

    await game.until(() => game.state.finished);

    expect(game.clips.played, <String>['picnic_tidy']);
    await game.close();
  });
}
