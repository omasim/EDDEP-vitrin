import 'dart:async';

import 'package:eddep/features/awakening_sky/presentation/awakening_cinema_screen.dart';
import 'package:eddep/features/awakening_sky/presentation/awakening_sky_screen.dart';
import 'package:eddep/features/awakening_sky/presentation/providers/awakening_sky_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_intro_video.dart';
import '../../support/scene_fakes.dart';

Widget _app(
  FakeIntroVideo video,
  FakeSpeech speech,
  FakeAudio audio, {
  VoidCallback? onOpenMap,
  FakeIntroVideo? talk,
}) {
  return ProviderScope(
    overrides: [
      introVideoPlaybackProvider.overrideWithValue(video),
      // Without a talking film the opening narrates as before.
      talkVideoPlaybackProvider.overrideWithValue(
        talk ?? FakeIntroVideo(canPlay: false),
      ),
      speechServiceProvider.overrideWithValue(speech),
      sceneAudioServiceProvider.overrideWithValue(audio),
    ],
    child: MaterialApp(home: AwakeningCinemaScreen(onOpenMap: onOpenMap)),
  );
}

Future<void> _advance(WidgetTester tester, Duration total) async {
  const Duration step = Duration(milliseconds: 100);
  for (Duration t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

Finder get _flower => find.bySemanticsLabel('Büyük pembe çiçek');

/// A talking film that never ends (Lila is still speaking).
class _SlowTalk extends FakeIntroVideo {
  @override
  Future<void> playSegment(Duration from, Duration to) async {
    await super.playSegment(from, to);
    await Completer<void>().future;
  }
}

void main() {
  testWidgets('plays the film, then narrates in order with short pauses', (
    tester,
  ) async {
    _size(tester, const Size(540, 960));
    final FakeIntroVideo video = FakeIntroVideo();
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    await tester.pumpWidget(_app(video, speech, audio));
    await _advance(tester, const Duration(milliseconds: 200));

    expect(video.calls, <String>['prepare', 'playUntil:8850']);
    expect(audio.ambienceStarts, 1);

    // Nothing is said while the light and the camera move.
    await _advance(tester, const Duration(milliseconds: 6200));
    expect(speech.lines, isEmpty);

    // Lila greets when the film shows her waving, so her words and her moving
    // hand and mouth go together.
    await _advance(tester, const Duration(milliseconds: 500));
    expect(speech.lines, <String>['Merhaba...']);
    expect(audio.ducks, greaterThan(0));

    await _advance(tester, const Duration(milliseconds: 300));
    expect(speech.lines, hasLength(1));
    await _advance(tester, const Duration(milliseconds: 300));
    expect(speech.lines, <String>['Merhaba...', 'Ben Lila.']);
    await _advance(tester, const Duration(milliseconds: 1000));
    expect(speech.lines, <String>[
      'Merhaba...',
      'Ben Lila.',
      'Bugün birlikte yeni güzellikler keşfedeceğiz.',
      'Çiçeğe dokunur musun?',
    ]);

    await _unmount(tester);
  });

  testWidgets(
    'the flower ignores touches until invited; then a touch leads to the map',
    (tester) async {
      _size(tester, const Size(540, 960));
      final FakeIntroVideo video = FakeIntroVideo();
      final FakeAudio audio = FakeAudio();
      int opened = 0;
      await tester.pumpWidget(
        _app(video, FakeSpeech(), audio, onOpenMap: () => opened++),
      );
      await _advance(tester, const Duration(seconds: 3));

      await tester.tapAt(const Offset(430, 560));
      await tester.pump();
      expect(audio.chimes, 0);
      expect(video.calls.where((String c) => c.startsWith('segment')), isEmpty);

      await _advance(tester, const Duration(seconds: 12));
      await tester.tapAt(const Offset(430, 560));
      await _advance(tester, const Duration(milliseconds: 300));
      expect(audio.chimes, 1);
      // The film answers the touch with the flower's glow.
      expect(video.calls, contains('segment:8850-10000'));
      expect(opened, 0, reason: 'warm light carries the opening on first');

      // More touches do not open the journey twice.
      await tester.tapAt(const Offset(430, 560));
      await _advance(tester, const Duration(milliseconds: 300));

      // Then the story goes straight on, with no long pause.
      await _advance(tester, const Duration(milliseconds: 400));
      expect(opened, 1);

      await _unmount(tester);
    },
  );

  group('with the talking film (Lila own voice)', () {
    testWidgets(
      'the awakening film hands over to the talking film; her voice, not the narration',
      (tester) async {
        _size(tester, const Size(540, 960));
        final FakeIntroVideo video = FakeIntroVideo();
        final FakeIntroVideo talk = FakeIntroVideo();
        final FakeSpeech speech = FakeSpeech();
        final FakeAudio audio = FakeAudio();
        int opened = 0;
        await tester.pumpWidget(
          _app(video, speech, audio, onOpenMap: () => opened++, talk: talk),
        );
        await _advance(tester, const Duration(seconds: 1));

        // The awakening film plays up to Lila standing in the meadow; then the
        // talking film plays, skipping its first, unfinished "Bugün birlikte".
        expect(video.calls, <String>['prepare', 'playUntil:6300']);
        expect(talk.calls, <String>[
          'prepare',
          'frame:0',
          'segment:0-2600',
          'segment:3450-9990',
        ]);

        // Her voice is in the film: nothing is narrated. The dawn keeps its
        // soft ambience, which gives way when the talking film takes over.
        await _advance(tester, const Duration(seconds: 15));
        expect(speech.lines, isEmpty);
        expect(audio.ambienceStarts, 1);
        expect(audio.stops, greaterThan(0));

        // The flower waits for the touch; the touch leads on at once.
        await tester.tapAt(const Offset(430, 560));
        await _advance(tester, const Duration(milliseconds: 300));
        expect(audio.chimes, 1);
        expect(
          video.calls.where((String c) => c.startsWith('segment')),
          isEmpty,
          reason: 'the talking film already rests on the glowing flower',
        );
        await _advance(tester, const Duration(milliseconds: 800));
        expect(opened, 1);

        await _unmount(tester);
      },
    );

    testWidgets('the flower does not answer before Lila has asked', (
      tester,
    ) async {
      _size(tester, const Size(540, 960));
      final FakeIntroVideo talk = _SlowTalk();
      final FakeAudio audio = FakeAudio();
      await tester.pumpWidget(
        _app(FakeIntroVideo(), FakeSpeech(), audio, talk: talk),
      );
      await _advance(tester, const Duration(seconds: 2));

      await tester.tapAt(const Offset(430, 560));
      await tester.pump();
      expect(audio.chimes, 0);

      await _unmount(tester);
    });

    testWidgets('reduced motion keeps the narration, not the talking film', (
      tester,
    ) async {
      _size(tester, const Size(540, 960));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final FakeIntroVideo talk = FakeIntroVideo();
      final FakeSpeech speech = FakeSpeech();
      await tester.pumpWidget(
        _app(FakeIntroVideo(), speech, FakeAudio(), talk: talk),
      );
      await _advance(tester, const Duration(milliseconds: 1500));

      expect(talk.calls, isEmpty);
      expect(speech.lines, <String>['Merhaba...']);

      await _unmount(tester);
    });
  });

  testWidgets('falls back to the drawn scene when the film cannot play', (
    tester,
  ) async {
    _size(tester, const Size(540, 960));
    final FakeSpeech speech = FakeSpeech();
    await tester.pumpWidget(
      _app(FakeIntroVideo(canPlay: false), speech, FakeAudio()),
    );
    await _advance(tester, const Duration(milliseconds: 300));

    expect(find.byType(AwakeningSkyScreen), findsOneWidget);
    await _advance(tester, const Duration(seconds: 14));
    expect(speech.lines, isNotEmpty);

    await _unmount(tester);
  });

  testWidgets('reduced motion shows still frames and opens the map at once', (
    tester,
  ) async {
    _size(tester, const Size(540, 960));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final FakeIntroVideo video = FakeIntroVideo();
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    int opened = 0;
    await tester.pumpWidget(
      _app(video, speech, audio, onOpenMap: () => opened++),
    );
    await _advance(tester, const Duration(milliseconds: 1500));

    expect(video.calls, <String>['prepare', 'frame:8850']);
    expect(speech.lines, <String>['Merhaba...']);

    await _advance(tester, const Duration(seconds: 8));
    await tester.tapAt(const Offset(430, 560));
    await _advance(tester, const Duration(milliseconds: 300));
    expect(audio.chimes, 1);
    expect(video.calls, contains('frame:10000'));
    expect(video.calls.where((String c) => c.startsWith('segment')), isEmpty);
    // With reduced motion the light is instant, so the journey opens at once.
    expect(opened, 1);

    await _unmount(tester);
  });

  testWidgets('leaving stops sound and speech and releases the film', (
    tester,
  ) async {
    _size(tester, const Size(540, 960));
    final FakeIntroVideo video = FakeIntroVideo();
    final FakeSpeech speech = FakeSpeech();
    final FakeAudio audio = FakeAudio();
    await tester.pumpWidget(_app(video, speech, audio));
    await _advance(tester, const Duration(seconds: 8));

    await _unmount(tester);
    expect(speech.stops, greaterThan(0));
    expect(audio.stops, greaterThan(0));

    final int lines = speech.lines.length;
    await tester.pump(const Duration(seconds: 30));
    expect(speech.lines, hasLength(lines));
  });

  testWidgets('landscape keeps the whole film frame visible', (tester) async {
    _size(tester, const Size(1100, 620));
    final SemanticsHandle semantics = tester.ensureSemantics();
    final FakeIntroVideo video = FakeIntroVideo();
    await tester.pumpWidget(_app(video, FakeSpeech(), FakeAudio()));
    await _advance(tester, const Duration(seconds: 1));

    final Rect hotspot = tester.getRect(_flower);
    expect(hotspot.left, greaterThanOrEqualTo(0));
    expect(hotspot.right, lessThanOrEqualTo(1100));
    expect(hotspot.shortestSide, greaterThan(88));

    await _unmount(tester);
    semantics.dispose();
  });
}
