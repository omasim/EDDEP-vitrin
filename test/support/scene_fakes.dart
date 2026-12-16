import 'package:eddep/features/awakening_sky/domain/services/scene_audio_service.dart';
import 'package:eddep/features/awakening_sky/domain/services/speech_service.dart';

/// Records what Lila would say. [canSpeak] false simulates a device without a
/// Turkish voice.
class FakeSpeech implements SpeechService {
  FakeSpeech({this.canSpeak = true});

  final bool canSpeak;
  final List<String> lines = <String>[];
  final List<double> pitches = <double>[];
  int stops = 0;

  @override
  Future<bool> speak(String text, {double pitch = 1.1}) async {
    lines.add(text);
    pitches.add(pitch);
    return canSpeak;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> dispose() async {}
}

class FakeAudio implements SceneAudioService {
  int ambienceStarts = 0;
  int chimes = 0;
  int applauses = 0;
  int stops = 0;
  int ducks = 0;

  @override
  Future<void> startAmbience() async => ambienceStarts++;

  @override
  Future<void> duck({required bool ducked}) async {
    if (ducked) ducks++;
  }

  @override
  Future<void> playChime() async => chimes++;

  @override
  Future<void> playApplause() async => applauses++;

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> dispose() async {}
}
