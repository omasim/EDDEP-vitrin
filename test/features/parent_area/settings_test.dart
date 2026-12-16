import 'package:eddep/core/settings/age_group.dart';
import 'package:eddep/core/settings/app_settings.dart';
import 'package:eddep/core/settings/settings_repository.dart';
import 'package:eddep/features/awakening_sky/data/tts_speech_service.dart';
import 'package:eddep/features/story_world/data/preferences_story_history_repository.dart';
import 'package:eddep/features/story_world/domain/story_completion.dart';
import 'package:eddep/features/story_world/domain/story_world.dart';
import 'package:eddep/features/story_world/presentation/state/story_player_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/story_harness.dart';

/// A stand-in for the platform's text-to-speech engine.
class _FakeTts extends FlutterTts {
  final List<double> volumes = <double>[];
  final List<double> pitches = <double>[];
  final List<String> spoken = <String>[];

  @override
  Future<dynamic> isLanguageAvailable(String language) async => true;

  @override
  Future<dynamic> setLanguage(String language) async => 1;

  @override
  Future<dynamic> awaitSpeakCompletion(bool awaitCompletion) async => 1;

  @override
  Future<dynamic> setSpeechRate(double rate) async => 1;

  @override
  Future<dynamic> setPitch(double pitch) async {
    pitches.add(pitch);
    return 1;
  }

  @override
  Future<dynamic> setVolume(double volume) async {
    volumes.add(volume);
    return 1;
  }

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    spoken.add(text);
    return 1;
  }

  @override
  Future<dynamic> stop() async => 1;
}

void main() {
  group('settings are kept on the device', () {
    test('every choice survives a restart', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final PreferencesSettingsRepository first = PreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      );
      expect(first.load().ageGroup, AgeGroup.threeToFour, reason: 'default');

      await first.save(
        const AppSettings(
          ageGroup: AgeGroup.fiveToSix,
          speechVolume: 0.4,
          songVolume: 0.6,
          ambienceVolume: 0.2,
          reduceMotion: true,
          notifications: NotificationSettings(
            enabled: true,
            quietEnabled: false,
            quietStartMinutes: 22 * 60,
            quietEndMinutes: 7 * 60 + 30,
            deliveryMode: DeliveryMode.atTime,
            deliveryMinutes: 18 * 60 + 15,
          ),
        ),
      );

      final AppSettings restored = PreferencesSettingsRepository(
        await SharedPreferences.getInstance(),
      ).load();
      expect(restored.ageGroup, AgeGroup.fiveToSix);
      expect(restored.speechVolume, 0.4);
      expect(restored.songVolume, 0.6);
      expect(restored.ambienceVolume, 0.2);
      expect(restored.reduceMotion, isTrue);
      expect(restored.notifications.enabled, isTrue);
      expect(restored.notifications.quietEnabled, isFalse);
      expect(restored.notifications.quietStartMinutes, 22 * 60);
      expect(restored.notifications.quietEndMinutes, 7 * 60 + 30);
      expect(restored.notifications.deliveryMode, DeliveryMode.atTime);
      expect(restored.notifications.deliveryMinutes, 18 * 60 + 15);
    });

    test(
      'notifications are off by default and damaged data falls back safely',
      () async {
        expect(const AppSettings().notifications.enabled, isFalse);
        SharedPreferences.setMockInitialValues(<String, Object>{
          'app_settings_v1': '{not json',
        });
        final AppSettings loaded = PreferencesSettingsRepository(
          await SharedPreferences.getInstance(),
        ).load();
        expect(loaded.ageGroup, AgeGroup.threeToFour);
        expect(loaded.notifications.enabled, isFalse);

        final AppSettings clamped = AppSettings.fromJson(<String, Object?>{
          'speech': 7,
          'songs': -3,
          'age': 'unknown',
        });
        expect(clamped.speechVolume, 1);
        expect(clamped.songVolume, 0);
        expect(clamped.ageGroup, AgeGroup.threeToFour);
      },
    );

    test(
      'the illustrated history is kept and unreadable entries are skipped',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final PreferencesStoryHistoryRepository repository =
            PreferencesStoryHistoryRepository(
              await SharedPreferences.getInstance(),
            );
        await repository.save(<StoryCompletion>[
          StoryCompletion(StoryId.kite, DateTime(2026, 9, 30, 10)),
          StoryCompletion(StoryId.picnic, DateTime(2026, 9, 30, 11)),
        ]);
        final List<StoryCompletion> again = PreferencesStoryHistoryRepository(
          await SharedPreferences.getInstance(),
        ).load();
        expect(again.map((StoryCompletion c) => c.story), <StoryId>[
          StoryId.kite,
          StoryId.picnic,
        ]);

        SharedPreferences.setMockInitialValues(<String, Object>{
          'story_history_v1':
              '[{"s":"kite","t":"2026-09-30T10:00:00.000"},{"s":"gone","t":"x"},5]',
        });
        final List<StoryCompletion> tolerant =
            PreferencesStoryHistoryRepository(
              await SharedPreferences.getInstance(),
            ).load();
        expect(tolerant, hasLength(1));
      },
    );
  });

  group('volume', () {
    test(
      'Lila speaks at the volume the parent set, read at each sentence',
      () async {
        final _FakeTts tts = _FakeTts();
        double volume = 0.3;
        final TtsSpeechService speech = TtsSpeechService(
          tts: tts,
          volume: () => volume,
        );

        await speech.speak('Merhaba.');
        volume = 0.8;
        await speech.speak('Ben Lila.', pitch: 1.35);
        volume = 0;
        await speech.speak('Sessiz.');

        expect(tts.spoken, <String>['Merhaba.', 'Ben Lila.', 'Sessiz.']);
        // The first entry is the engine preparation; then one per sentence.
        expect(tts.volumes.skip(1), <double>[0.3, 0.8, 0]);
        expect(tts.pitches, contains(1.35));
      },
    );
  });

  group('age group', () {
    test('5–6 is given more time and a question before the direct hint', () {
      expect(
        AgeGroup.fiveToSix.hintAfter,
        greaterThan(AgeGroup.threeToFour.hintAfter),
      );
      expect(
        AgeGroup.fiveToSix.autoAfter,
        greaterThan(AgeGroup.threeToFour.autoAfter),
      );
      expect(AgeGroup.fiveToSix.asksQuestionFirst, isTrue);
      expect(AgeGroup.threeToFour.asksQuestionFirst, isFalse);
    });

    testWidgets('3–4: the direct hint comes first and soon', (tester) async {
      final StoryHarness h = await openStory(
        tester,
        const StoryRun(StoryId.ablution),
      );
      await h.waitForDock('order');
      final int before = h.speech.lines.length;

      await h.advance(
        AgeGroup.threeToFour.hintAfter - const Duration(seconds: 1),
      );
      expect(h.speech.lines, hasLength(before));
      await h.advance(const Duration(seconds: 2));
      expect(h.speech.lines.last, 'Önce ellerimizle başlıyoruz.');
      expect(h.state.dock!.hintOption, 'hands');
    });

    testWidgets('5–6: a question first, the direct hint a little later', (
      tester,
    ) async {
      final StoryHarness h = await openStory(
        tester,
        const StoryRun(StoryId.ablution),
        settings: const AppSettings(ageGroup: AgeGroup.fiveToSix),
      );
      await h.waitForDock('order');
      final int before = h.speech.lines.length;

      // Where the 3–4 hint would already have come, nothing has happened yet.
      await h.advance(
        AgeGroup.threeToFour.hintAfter + const Duration(seconds: 2),
      );
      expect(h.speech.lines, hasLength(before));
      expect(h.state.dock!.hintOption, isNull);

      await h.advance(
        AgeGroup.fiveToSix.hintAfter - AgeGroup.threeToFour.hintAfter,
      );
      expect(h.speech.lines.last, 'Sence şimdi hangisine dokunalım?');
      expect(
        h.state.dock!.hintOption,
        'hands',
        reason: 'the right picture glows',
      );

      await h.advance(AgeGroup.questionToDirect + const Duration(seconds: 1));
      expect(h.speech.lines.last, 'Önce ellerimizle başlıyoruz.');
    });

    testWidgets(
      'changing the age mid-question does not disturb it; the next question uses it',
      (tester) async {
        final StoryHarness h = await openStory(
          tester,
          const StoryRun(StoryId.ablution),
        );
        await h.waitForDock('order');
        final int before = h.speech.lines.length;

        await h.advance(const Duration(seconds: 3));
        await h.changeSettings(
          (AppSettings s) => s.copyWith(ageGroup: AgeGroup.fiveToSix),
        );

        // This question keeps its 3–4 timing: the direct hint still arrives.
        await h.advance(AgeGroup.threeToFour.hintAfter);
        expect(h.speech.lines.sublist(before), <String>[
          'Önce ellerimizle başlıyoruz.',
        ]);
        expect(h.state.finished, isFalse);

        // The next question uses 5–6: it stays quiet at the old hint time.
        h.controller.pick('hands');
        await h.until(
          () => h.state.done.contains('hands') && h.state.dock!.enabled,
        );
        final int mark = h.speech.lines.length;
        await h.advance(
          AgeGroup.threeToFour.hintAfter + const Duration(seconds: 2),
        );
        expect(h.speech.lines, hasLength(mark));
      },
    );
  });
}
