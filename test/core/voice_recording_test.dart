import 'package:eddep/core/narration/voice_id.dart';
import 'package:eddep/features/awakening_sky/data/recorded_speech_service.dart';
import 'package:eddep/features/awakening_sky/domain/services/speech_service.dart';
import 'package:eddep/features/story_world/domain/story.dart';
import 'package:eddep/features/story_world/domain/story_scripts.dart';
import 'package:eddep/features/story_world/domain/story_step.dart';
import 'package:eddep/features/story_world/domain/story_world.dart';
import 'package:eddep/features/story_world/domain/voice_lines.dart';
import 'package:flutter_test/flutter_test.dart';

class _Voice implements SpeechService {
  final List<String> spoken = <String>[];
  int stops = 0;

  @override
  Future<bool> speak(
    String text, {
    double pitch = SpeechService.defaultPitch,
  }) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> dispose() async {}
}

void main() {
  group('voice ids', () {
    test('the same sentence always gets the same 8-digit id', () {
      expect(voiceIdOf('Merhaba...'), voiceIdOf('Merhaba...'));
      expect(voiceIdOf('Merhaba...'), matches(RegExp(r'^[0-9a-f]{8}$')));
      expect(voiceIdOf('  Merhaba...  '), voiceIdOf('Merhaba...'));
      expect(voiceIdOf('Ben Lila.'), isNot(voiceIdOf('Merhaba...')));
    });

    test('ids are stable (recordings are named with them)', () {
      expect(voiceIdOf('Merhaba...'), '7f5d9195');
      expect(voiceIdOf('Ben Lila.'), '950a5ec8');
    });
  });

  group('the voice-over list', () {
    test('every sentence a story says is in it, once, with its own id', () {
      final List<VoiceLine> lines = allVoiceLines();
      final Set<String> texts = lines.map((VoiceLine l) => l.text).toSet();
      expect(texts, hasLength(lines.length), reason: 'no duplicates');
      expect(
        lines.map((VoiceLine l) => voiceIdOf(l.text)).toSet(),
        hasLength(lines.length),
        reason: 'no two sentences share a file name',
      );

      void expectSaid(List<StoryStep> steps) {
        for (final StoryStep step in steps) {
          switch (step) {
            case Say():
              expect(texts, contains(step.text));
            case PlayClip():
              if (step.say != null) expect(texts, contains(step.say!.text));
            case Ask():
              for (final String hint in step.hints.values) {
                expect(texts, contains(hint));
              }
              step.reactions.values.forEach(expectSaid);
            case Branch():
              expectSaid(step.build(<String, String>{'first': 'efe'}));
              expectSaid(step.build(<String, String>{'first': 'mina'}));
            case Song():
              for (final String verse in step.lines) {
                expect(texts, contains(verse));
              }
            case Pause() || SetScene() || Mark() || Recording():
              break;
          }
        }
      }

      for (final StoryId id in StoryId.values) {
        for (final StoryChapter chapter in StoryScripts.of(id).chapters) {
          expectSaid(chapter.steps);
        }
      }
      for (final String line in MapScript.introduction) {
        expect(texts, contains(line));
      }
      expect(texts, contains(MapScript.catchTheButterfly));
    });
  });

  group('recorded voice', () {
    test(
      'a sentence without a recording is spoken by the device voice',
      () async {
        final _Voice device = _Voice();
        final RecordedSpeechService voice = RecordedSpeechService(device);

        expect(await voice.speak('Merhaba...', pitch: 1.3), isTrue);
        expect(device.spoken, <String>['Merhaba...']);

        await voice.stop();
        expect(device.stops, 1);
        await voice.dispose();
      },
    );

    test('after it is disposed nothing is spoken', () async {
      final _Voice device = _Voice();
      final RecordedSpeechService voice = RecordedSpeechService(device);
      await voice.dispose();

      expect(await voice.speak('Merhaba...'), isFalse);
      expect(device.spoken, isEmpty);
    });
  });
}
