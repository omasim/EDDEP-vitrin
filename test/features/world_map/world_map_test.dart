import 'package:eddep/app/router/app_router.dart';
import 'package:eddep/app/router/app_routes.dart';
import 'package:eddep/features/awakening_sky/presentation/providers/awakening_sky_providers.dart';
import 'package:eddep/features/good_behavior_world/presentation/good_behavior_world_screen.dart';
import 'package:eddep/features/nature_world/presentation/nature_world_screen.dart';
import 'package:eddep/features/nature_world/presentation/widgets/activity_card.dart';
import 'package:eddep/features/prayer_garden/presentation/prayer_garden_screen.dart';
import 'package:eddep/features/world_map/presentation/painting/map_layout.dart';
import 'package:eddep/features/world_map/presentation/widgets/island_button.dart';
import 'package:eddep/features/world_map/presentation/world_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/scene_fakes.dart';

const String _question = 'Bugün hangi dünyaya gitmek istersin?';

Future<GoRouter> _pumpApp(
  WidgetTester tester,
  FakeSpeech speech,
  FakeAudio audio,
) async {
  final GoRouter router = createAppRouter(
    initialLocation: AppRoutes.classicMap,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        speechServiceProvider.overrideWithValue(speech),
        sceneAudioServiceProvider.overrideWithValue(audio),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return router;
}

/// Advances time in frames so animations and timers run like on a device.
Future<void> _advance(WidgetTester tester, Duration total) async {
  const Duration step = Duration(milliseconds: 100);
  for (Duration t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

void _portrait(WidgetTester tester) {
  tester.view.physicalSize = const Size(540, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  group('MapLayout', () {
    for (final Size size in const <Size>[
      Size(540, 1000),
      Size(390, 844),
      Size(768, 1024),
      Size(1100, 620),
      Size(844, 390),
      Size(1280, 800),
    ]) {
      test('islands are large and separate on $size', () {
        final MapLayout layout = MapLayout.from(size);
        final List<Rect> rects = layout.islands.values.toList();
        for (final Rect r in rects) {
          expect(r.shortestSide, greaterThan(size.shortestSide * 0.2));
          final Rect screen = Offset.zero & size;
          expect(
            screen.contains(r.topLeft) && screen.contains(r.bottomRight),
            isTrue,
          );
        }
        for (int i = 0; i < rects.length; i++) {
          for (int j = i + 1; j < rects.length; j++) {
            expect(rects[i].overlaps(rects[j]), isFalse);
          }
        }
      });
    }
  });

  testWidgets('opens on the map and Lila asks her question', (tester) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    await _pumpApp(tester, speech, audio);

    expect(find.byType(WorldMapScreen), findsOneWidget);
    expect(find.byType(IslandButton), findsNWidgets(3));
    expect(audio.ambienceStarts, 1);
    expect(speech.lines, isEmpty);

    await _advance(tester, const Duration(milliseconds: 1600));
    expect(speech.lines, <String>[_question]);

    await _unmount(tester);
    expect(audio.stops, greaterThan(0));
  });

  testWidgets('touching an island flies there, then opens the world', (
    tester,
  ) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    await _pumpApp(tester, speech, audio);
    await _advance(tester, const Duration(milliseconds: 2000));

    await tester.tap(find.bySemanticsLabel('Allah’ın Güzel Dünyası'));
    await _advance(tester, const Duration(milliseconds: 1500));
    expect(
      find.byType(NatureWorldScreen),
      findsNothing,
      reason: 'still flying',
    );

    await _advance(tester, const Duration(milliseconds: 2500));
    expect(find.byType(NatureWorldScreen), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('Lila introduces each activity and the map restarts on return', (
    tester,
  ) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    final GoRouter router = await _pumpApp(tester, speech, audio);
    await _advance(tester, const Duration(milliseconds: 2000));

    await tester.tap(find.byType(IslandButton).first);
    await _advance(tester, const Duration(seconds: 5));
    await _advance(tester, const Duration(seconds: 2));
    expect(speech.lines.last, 'Hangisini keşfetmek istersin?');
    expect(find.byType(ActivityCard), findsNWidgets(5));

    await tester.tap(find.bySemanticsLabel('Kuş Sesleri'));
    await _advance(tester, const Duration(milliseconds: 300));
    expect(audio.chimes, 1);
    expect(speech.lines.last, contains('Kuş Sesleri'));

    router.pop();
    await _advance(tester, const Duration(seconds: 4));
    expect(find.byType(WorldMapScreen), findsOneWidget);
    expect(speech.lines.where((String l) => l == _question), hasLength(2));

    await _unmount(tester);
  });

  testWidgets('the other worlds open without invented activities', (
    tester,
  ) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech();
    final GoRouter router = await _pumpApp(tester, speech, FakeAudio());
    await _advance(tester, const Duration(milliseconds: 2000));

    router.go(AppRoutes.classicKindnessWorld);
    await _advance(tester, const Duration(seconds: 2));
    expect(find.byType(GoodBehaviorWorldScreen), findsOneWidget);
    expect(find.byType(ActivityCard), findsNothing);

    router.go(AppRoutes.classicPrayerGarden);
    await _advance(tester, const Duration(seconds: 2));
    expect(find.byType(PrayerGardenScreen), findsOneWidget);
    expect(find.byType(ActivityCard), findsNothing);

    await _unmount(tester);
  });

  testWidgets('keeps its flow when no voice is available', (tester) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech(canSpeak: false);
    await _pumpApp(tester, speech, FakeAudio());
    await _advance(tester, const Duration(seconds: 4));

    await tester.tap(find.byType(IslandButton).at(2));
    await _advance(tester, const Duration(seconds: 5));
    expect(find.byType(PrayerGardenScreen), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('reduced motion completes the journey almost at once', (
    tester,
  ) async {
    _portrait(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final FakeSpeech speech = FakeSpeech();
    await _pumpApp(tester, speech, FakeAudio());
    await _advance(tester, const Duration(milliseconds: 900));
    expect(speech.lines, <String>[_question]);

    await tester.tap(find.byType(IslandButton).at(1));
    await _advance(tester, const Duration(milliseconds: 700));
    expect(find.byType(GoodBehaviorWorldScreen), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('leaving the map mid-question silences Lila', (tester) async {
    _portrait(tester);
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    await _pumpApp(tester, speech, audio);
    await _advance(tester, const Duration(milliseconds: 1500));

    await _unmount(tester);
    expect(speech.stops, greaterThan(0));
    expect(audio.stops, greaterThan(0));
  });
}
