import 'package:eddep/app/router/app_router.dart';
import 'package:eddep/app/router/app_routes.dart';
import 'package:eddep/features/awakening_sky/presentation/providers/awakening_sky_providers.dart';
import 'package:eddep/features/story_world/data/shared_preferences_story_memory_repository.dart';
import 'package:eddep/features/story_world/domain/story_world.dart';
import 'package:eddep/features/story_world/presentation/providers/story_providers.dart';
import 'package:eddep/features/story_world/presentation/screens/story_islands_screen.dart';
import 'package:eddep/features/story_world/presentation/screens/story_map_screen.dart';
import 'package:eddep/features/story_world/presentation/screens/world_page_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_intro_video.dart';
import '../../support/fake_story_audio.dart';
import '../../support/scene_fakes.dart';

/// A film whose segments take as long as they are long, like the real one.
class _TimedVideo extends FakeIntroVideo {
  _TimedVideo({super.canPlay});

  @override
  Future<void> playSegment(Duration from, Duration to) async {
    await super.playSegment(from, to);
    await Future<void>.delayed(to - from);
  }
}

class _App {
  _App(this.router, this.speech, this.audio, this.songs, this.video);

  final GoRouter router;
  final FakeSpeech speech;
  final FakeAudio audio;
  final FakeStoryAudio songs;
  final FakeIntroVideo video;
}

Future<_App> _pump(
  WidgetTester tester, {
  String location = AppRoutes.mapJourney,
  Size size = const Size(540, 960),
  Set<String> songs = const <String>{},
  bool canPlay = true,
  bool timed = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = createAppRouter(initialLocation: location);
  final FakeSpeech speech = FakeSpeech();
  final FakeAudio audio = FakeAudio();
  final FakeStoryAudio recordings = FakeStoryAudio(available: songs);
  final FakeIntroVideo video = timed
      ? _TimedVideo(canPlay: canPlay)
      : FakeIntroVideo(canPlay: canPlay);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        speechServiceProvider.overrideWithValue(speech),
        sceneAudioServiceProvider.overrideWithValue(audio),
        storyAudioServiceProvider.overrideWithValue(recordings),
        storyMemoryRepositoryProvider.overrideWithValue(
          InMemoryStoryMemoryRepository(),
        ),
        journeyVideoPlaybackProvider.overrideWithValue(video),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return _App(router, speech, audio, recordings, video);
}

Future<void> _advance(WidgetTester tester, Duration total) async {
  const Duration step = Duration(milliseconds: 100);
  for (Duration t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  testWidgets('the film flows into the map of worlds without a cut', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final _App app = await _pump(tester);
    await _advance(tester, const Duration(milliseconds: 1000));

    // The forest run is playing: the touch, the joy and the clapping.
    expect(app.video.calls, <String>['prepare', 'segment:0-8800']);
    expect(find.byType(StoryMapScreen), findsNothing);
    expect(app.audio.applauses, 0);

    // Applause answers Lila's joy; no recording of the song is bundled, so
    // nothing is played or faked for it.
    await _advance(tester, const Duration(milliseconds: 1000));
    expect(app.audio.applauses, 1);
    expect(app.songs.played, isEmpty);
    expect(app.speech.lines, isEmpty);

    // After a swirl of light the islands follow at once; the part of the
    // film with the game menu is never played.
    await _advance(tester, const Duration(milliseconds: 7500));
    expect(app.video.calls, <String>[
      'prepare',
      'segment:0-8800',
      'segment:13000-17400',
    ]);
    expect(find.byType(StoryMapScreen), findsNothing);

    // Lila's greeting rests; the map page fades in over it, then the film is
    // released and Lila introduces the worlds.
    await _advance(tester, const Duration(milliseconds: 6000));
    expect(find.byType(StoryMapScreen), findsOneWidget);
    expect(app.video.disposed, isTrue);
    for (final StoryWorld world in StoryWorld.values) {
      expect(find.bySemanticsLabel(world.title), findsOneWidget);
    }
    await _advance(tester, const Duration(seconds: 6));
    expect(app.speech.lines, <String>[
      'Vay! Çiçeğimiz bizi yeni dünyalara getirdi.',
      'Doğayı keşfedebilir, arkadaşlarımıza iyilik yapabilir, soframıza teşekkür edebilir ya da huzurlu bahçemizi ziyaret edebiliriz.',
      'Hangisine birlikte gidelim?',
    ]);

    await _unmount(tester);
    semantics.dispose();
  });

  testWidgets('the opening song plays in the forest when it is bundled', (
    tester,
  ) async {
    final _App app = await _pump(tester, songs: <String>{'opening_song'});
    await _advance(tester, const Duration(milliseconds: 3000));
    expect(app.songs.played, <String>['opening_song']);

    // Lila waits for the song before she speaks to the child.
    await _advance(tester, const Duration(seconds: 16));
    expect(find.byType(StoryMapScreen), findsOneWidget);
    expect(app.speech.lines, isEmpty);

    app.songs.current!.complete();
    await _advance(tester, const Duration(milliseconds: 3000));
    expect(app.speech.lines, isNotEmpty);

    await _unmount(tester);
  });

  testWidgets('touching a world opens it and stops the opening sound', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final _App app = await _pump(tester, songs: <String>{'opening_song'});
    await _advance(tester, const Duration(seconds: 16));

    final int stops = app.songs.stops;
    // A world that shows its doors (some islands play their game at once).
    await tester.tap(find.bySemanticsLabel(StoryWorld.discoverBeauty.title));
    await _advance(tester, const Duration(seconds: 2));
    expect(find.byType(WorldPageScreen), findsOneWidget);
    expect(app.songs.stops, greaterThan(stops));

    await _unmount(tester);
    semantics.dispose();
  });

  testWidgets('the map alone is shown later, without the film', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final _App app = await _pump(tester, location: AppRoutes.map);
    await _advance(tester, const Duration(seconds: 2));

    expect(find.byType(StoryIslandsScreen), findsNothing);
    expect(find.byType(StoryMapScreen), findsOneWidget);
    expect(app.video.calls, isEmpty);
    expect(app.audio.applauses, 0);

    await _unmount(tester);
    semantics.dispose();
  });

  testWidgets('without a film the map is shown at once', (tester) async {
    final _App app = await _pump(tester, canPlay: false);
    await _advance(tester, const Duration(milliseconds: 500));

    expect(find.byType(StoryMapScreen), findsOneWidget);
    expect(app.audio.applauses, 0);

    await _unmount(tester);
  });

  testWidgets('reduced motion shows the map at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final _App app = await _pump(tester);
    await _advance(tester, const Duration(milliseconds: 500));

    expect(find.byType(StoryMapScreen), findsOneWidget);
    expect(app.video.calls, isEmpty);

    await _unmount(tester);
  });

  testWidgets('leaving stops sound and speech', (tester) async {
    final _App app = await _pump(
      tester,
      songs: <String>{'opening_song'},
      timed: false,
    );
    await _advance(tester, const Duration(seconds: 3));

    await _unmount(tester);
    expect(app.songs.stops, greaterThan(0));
    expect(app.audio.stops, greaterThan(0));
  });
}
