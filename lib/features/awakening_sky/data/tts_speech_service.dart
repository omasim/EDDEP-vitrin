import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

import '../domain/awakening_script.dart';
import '../domain/services/speech_service.dart';

/// [SpeechService] backed by the device's text-to-speech engine.
///
/// Turkish support is verified once, lazily. When the platform has no plugin
/// implementation or no Turkish voice, [speak] simply returns `false`.
class TtsSpeechService implements SpeechService {
  /// [volume] gives the parents' speech-volume setting (0..1) at the moment
  /// each sentence is spoken.
  TtsSpeechService({FlutterTts? tts, double Function()? volume})
    : _tts = tts ?? FlutterTts(),
      _volume = volume ?? (() => 1);

  final FlutterTts _tts;
  final double Function() _volume;
  Future<bool>? _ready;
  bool _disposed = false;

  Future<bool> _ensureReady() => _ready ??= _prepare();

  Future<bool> _prepare() async {
    try {
      final dynamic available = await _tts.isLanguageAvailable(
        AwakeningScript.languageTag,
      );
      if (available != true && available != 1) return false;
      final dynamic languageSet = await _tts.setLanguage(
        AwakeningScript.languageTag,
      );
      if (languageSet != null && languageSet != 1 && languageSet != true) {
        return false;
      }
      await _tts.awaitSpeakCompletion(true);
      // Slow, warm delivery: short sentences for young listeners.
      await _tts.setSpeechRate(0.4);
      await _tts.setPitch(1.1);
      await _tts.setVolume(1);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> speak(
    String text, {
    double pitch = SpeechService.defaultPitch,
  }) async {
    if (_disposed || !await _ensureReady() || _disposed) return false;
    try {
      // Some engines never report completion; never let that stall the scene.
      await _tts.setPitch(pitch);
      await _tts.setVolume(_volume().clamp(0.0, 1.0));
      final Duration limit = Duration(seconds: 4 + text.length ~/ 6);
      final dynamic result = await _tts.speak(text).timeout(limit);
      return result == 1 || result == true;
    } on TimeoutException {
      await stop();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Nothing to stop on platforms without an engine.
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await stop();
  }
}
