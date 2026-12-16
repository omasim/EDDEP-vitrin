import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/narration/narrator.dart';
import '../../../awakening_sky/domain/services/scene_audio_service.dart';
import '../../../awakening_sky/domain/services/speech_service.dart';
import '../../../awakening_sky/presentation/providers/awakening_sky_providers.dart';
import '../../domain/map_script.dart';
import '../../domain/map_timeline.dart';
import '../../domain/world.dart';

enum MapPhase {
  /// The child is looking at the map; every island can be chosen.
  browsing,

  /// Lila's balloon is flying to [WorldMapState.destination].
  travelling,

  /// The balloon has landed; the destination world should open now.
  arrived,
}

class WorldMapState {
  const WorldMapState({
    this.phase = MapPhase.browsing,
    this.destination,
    this.isSpeaking = false,
  });

  final MapPhase phase;
  final World? destination;

  /// True while Lila is talking (drives her mouth).
  final bool isSpeaking;

  WorldMapState copyWith({
    MapPhase? phase,
    World? destination,
    bool clearDestination = false,
    bool? isSpeaking,
  }) {
    return WorldMapState(
      phase: phase ?? this.phase,
      destination: clearDestination ? null : destination ?? this.destination,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }
}

/// Runs the map: Lila's question, the choice of a world and the balloon trip.
///
/// One instance lives per visit to the map (auto-disposed). While a world is
/// open on top of the map, [suspend] silences it and [resume] restarts Lila's
/// question when the child comes back.
class WorldMapController extends Notifier<WorldMapState> {
  late SceneAudioService _audio;
  late Narrator _narrator;
  late MapTimeline _timeline;

  bool _started = false;
  bool _active = true;

  @override
  WorldMapState build() {
    final SpeechService speech = ref.watch(speechServiceProvider);
    _audio = ref.watch(sceneAudioServiceProvider);
    _narrator = Narrator(speech.speak, speech.stop);
    _timeline = MapTimeline.standard;
    ref.onDispose(() {
      _active = false;
      _narrator.dispose();
      unawaited(_audio.stop());
    });
    return const WorldMapState();
  }

  /// Starts ambience and Lila's question once. Later calls are ignored.
  void start({required bool reduceMotion}) {
    if (_started || !_active) return;
    _started = true;
    _timeline = MapTimeline.of(reduceMotion: reduceMotion);
    unawaited(_askQuestion(initialDelay: _timeline.questionDelay));
  }

  /// The child chose [world]: stop talking and fly there.
  void selectWorld(World world) {
    if (!_active || state.phase != MapPhase.browsing) return;
    unawaited(_narrator.cancel()); // interrupts the question mid-sentence
    final int token = _narrator.begin();
    state = state.copyWith(
      phase: MapPhase.travelling,
      destination: world,
      isSpeaking: false,
    );
    unawaited(_travel(token));
  }

  /// A world opened on top of the map: silence everything.
  Future<void> suspend() async {
    if (!_active) return;
    await _narrator.cancel();
    unawaited(_audio.stop());
    state = state.copyWith(isSpeaking: false);
  }

  /// The child is back on the map: return the balloon and ask again.
  void resume() {
    if (!_active) return;
    state = state.copyWith(phase: MapPhase.browsing, clearDestination: true);
    unawaited(_askQuestion(initialDelay: _timeline.questionDelay));
  }

  Future<void> _travel(int token) async {
    if (!await _narrator.wait(token, _timeline.travel)) return;
    if (!await _narrator.wait(token, _timeline.arrivalPause)) return;
    state = state.copyWith(phase: MapPhase.arrived);
  }

  Future<void> _askQuestion({required Duration initialDelay}) async {
    final int token = _narrator.begin();
    unawaited(_audio.startAmbience());
    if (!await _narrator.wait(token, initialDelay)) return;
    await _narrator.say(
      token,
      MapScript.question,
      onSpeaking: (bool speaking) {
        if (_narrator.isCurrent(token)) {
          state = state.copyWith(isSpeaking: speaking);
        }
      },
    );
  }
}
