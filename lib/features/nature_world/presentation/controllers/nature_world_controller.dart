import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/narration/narrator.dart';
import '../../../awakening_sky/domain/services/scene_audio_service.dart';
import '../../../awakening_sky/domain/services/speech_service.dart';
import '../../../awakening_sky/presentation/providers/awakening_sky_providers.dart';
import '../../domain/nature_activity.dart';
import '../../domain/nature_script.dart';

class NatureWorldState {
  const NatureWorldState({
    this.selected,
    this.isSpeaking = false,
    this.selections = 0,
  });

  final NatureActivity? selected;

  /// True while Lila is talking (drives her mouth and the card's glow).
  final bool isSpeaking;

  /// How many cards were chosen so far (makes Lila hop each time).
  final int selections;

  NatureWorldState copyWith({
    NatureActivity? selected,
    bool? isSpeaking,
    int? selections,
  }) {
    return NatureWorldState(
      selected: selected ?? this.selected,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      selections: selections ?? this.selections,
    );
  }
}

/// Lila welcomes the child and introduces each activity aloud when chosen.
class NatureWorldController extends Notifier<NatureWorldState> {
  static const Duration _welcomeDelay = Duration(milliseconds: 900);

  late Narrator _narrator;
  late SceneAudioService _audio;
  bool _started = false;
  bool _active = true;

  @override
  NatureWorldState build() {
    final SpeechService speech = ref.watch(speechServiceProvider);
    _audio = ref.watch(sceneAudioServiceProvider);
    _narrator = Narrator(speech.speak, speech.stop);
    ref.onDispose(() {
      _active = false;
      _narrator.dispose();
      unawaited(_audio.stop());
    });
    return const NatureWorldState();
  }

  void start() {
    if (_started || !_active) return;
    _started = true;
    unawaited(_speak(NatureScript.prompt, delay: _welcomeDelay));
  }

  /// The child chose [activity]: chime, then Lila introduces it.
  void select(NatureActivity activity) {
    if (!_active) return;
    state = state.copyWith(
      selected: activity,
      selections: state.selections + 1,
      isSpeaking: false,
    );
    unawaited(_audio.playChime());
    unawaited(_speak(activity.introduction));
  }

  Future<void> _speak(String text, {Duration delay = Duration.zero}) async {
    unawaited(_narrator.cancel());
    final int token = _narrator.begin();
    if (!await _narrator.wait(token, delay)) return;
    await _narrator.say(
      token,
      text,
      onSpeaking: (bool speaking) {
        if (_narrator.isCurrent(token)) {
          state = state.copyWith(isSpeaking: speaking);
        }
      },
    );
  }
}
