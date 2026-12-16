import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/awakening_phase.dart';
import '../../domain/awakening_script.dart';
import '../../domain/services/scene_audio_service.dart';
import '../../domain/services/speech_service.dart';
import '../../domain/sky_timeline.dart';
import '../providers/awakening_sky_providers.dart';

/// Snapshot of the scene that the UI renders.
class AwakeningSkyState {
  const AwakeningSkyState({
    this.phase = AwakeningPhase.dawn,
    this.isSpeaking = false,
    this.flowerTouches = 0,
  });

  final AwakeningPhase phase;

  /// True while Lila is talking (drives her mouth).
  final bool isSpeaking;

  /// How many times the child touched the flower.
  final int flowerTouches;

  AwakeningSkyState copyWith({
    AwakeningPhase? phase,
    bool? isSpeaking,
    int? flowerTouches,
  }) {
    return AwakeningSkyState(
      phase: phase ?? this.phase,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      flowerTouches: flowerTouches ?? this.flowerTouches,
    );
  }
}

/// Runs the scene's timeline: light, camera, Lila's narration and the flower.
///
/// One instance lives per visit to the scene (auto-disposed), so re-entering
/// the scene always restarts the sequence from the beginning.
class AwakeningSkyController extends Notifier<AwakeningSkyState> {
  late SpeechService _speech;
  late SceneAudioService _audio;

  bool _started = false;
  bool _active = true;
  Timer? _pauseTimer;
  Completer<void>? _pauseCompleter;

  @override
  AwakeningSkyState build() {
    // Watched (not just read) so these auto-disposing services stay alive for
    // as long as the scene does, and resolved eagerly because providers cannot
    // be read while this one is disposing.
    _speech = ref.watch(speechServiceProvider);
    _audio = ref.watch(sceneAudioServiceProvider);
    ref.onDispose(_shutDown);
    return const AwakeningSkyState();
  }

  /// Starts the sequence once. Later calls are ignored.
  ///
  /// [timeline] overrides the default pacing (the filmed opening supplies its
  /// own).
  void start({required bool reduceMotion, SkyTimeline? timeline}) {
    if (_started || !_active) return;
    _started = true;
    unawaited(_run(timeline ?? SkyTimeline.of(reduceMotion: reduceMotion)));
  }

  /// The talking film has ended with Lila's invitation: the flower waits for
  /// the child's touch.
  void markFlowerReady() {
    if (_active) _setPhase(AwakeningPhase.flowerReady);
  }

  /// The child touched the flower: chime and let the UI react.
  void touchFlower() {
    // The flower answers as soon as the film reaches Lila's greeting pose; the
    // child never has to wait for the narration to finish.
    if (!_active || !state.phase.isAtLeast(AwakeningPhase.greeting)) return;
    state = state.copyWith(flowerTouches: state.flowerTouches + 1);
    unawaited(_audio.playChime());
  }

  Future<void> _run(SkyTimeline timeline) async {
    unawaited(_audio.startAmbience());

    if (!await _wait(timeline.dawn)) return;
    _setPhase(AwakeningPhase.descending);

    if (!await _wait(timeline.descent)) return;
    _setPhase(AwakeningPhase.greeting);

    for (final NarrationLine line in AwakeningScript.greeting) {
      if (!await _say(line.text)) return;
      final Duration cap = timeline.maxPause ?? line.pauseAfter;
      final Duration pause = line.pauseAfter < cap ? line.pauseAfter : cap;
      if (pause > Duration.zero && !await _wait(pause)) {
        return;
      }
    }

    // Let the flower start growing, then Lila asks about it.
    _setPhase(AwakeningPhase.flowerPrompt);
    if (!await _wait(timeline.flowerAppear)) return;
    if (!await _say(AwakeningScript.flowerPrompt.text)) return;
    _setPhase(AwakeningPhase.flowerReady);
  }

  /// Speaks [text]. When no voice is available the sentence keeps a natural
  /// duration so the animation flow is unchanged. Returns false once disposed.
  Future<bool> _say(String text) async {
    if (!_active) return false;
    state = state.copyWith(isSpeaking: true);
    unawaited(_audio.duck(ducked: true));
    final Stopwatch spoken = Stopwatch()..start();
    final bool didSpeak = await _speech.speak(text);
    if (!_active) return false;
    if (!didSpeak) {
      final Duration natural = Duration(milliseconds: 1200 + text.length * 70);
      final Duration remaining = natural - spoken.elapsed;
      if (remaining > Duration.zero && !await _wait(remaining)) return false;
    }
    state = state.copyWith(isSpeaking: false);
    unawaited(_audio.duck(ducked: false));
    return true;
  }

  void _setPhase(AwakeningPhase phase) {
    if (_active) state = state.copyWith(phase: phase);
  }

  /// Cancellable delay. Returns false if the scene was disposed meanwhile.
  Future<bool> _wait(Duration duration) async {
    if (!_active) return false;
    if (duration <= Duration.zero) return true;
    final Completer<void> completer = _pauseCompleter = Completer<void>();
    _pauseTimer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    return _active;
  }

  void _shutDown() {
    _active = false;
    _pauseTimer?.cancel();
    final Completer<void>? completer = _pauseCompleter;
    if (completer != null && !completer.isCompleted) completer.complete();
    unawaited(_speech.stop());
    unawaited(_audio.stop());
  }
}
