import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/settings/age_group.dart';
import '../../../../core/settings/settings_providers.dart';
import '../../../../shared/narration/narrator.dart';
import '../../../awakening_sky/domain/services/scene_audio_service.dart';
import '../../../awakening_sky/domain/services/speech_service.dart';
import '../../../awakening_sky/presentation/providers/awakening_sky_providers.dart';
import '../../domain/services/story_audio_service.dart';
import '../../domain/services/story_clip_service.dart';
import '../../domain/story.dart';
import '../../domain/story_scripts.dart';
import '../../domain/story_step.dart';
import '../../domain/story_world.dart';
import '../../domain/voice_lines.dart';
import '../providers/story_providers.dart';
import '../state/story_player_state.dart';

/// Runs one story: narration, touch invitations, songs and the memory.
///
/// Nothing can be failed. A touch on the "wrong" picture only makes Lila point
/// to the right one; if the child does nothing a hint appears and, after a
/// while, Lila carries on for them, so a story always reaches its end.
class StoryPlayerController extends Notifier<StoryPlayerState> {
  StoryPlayerController(this.run);

  final StoryRun run;

  /// Spoken as the first hint for older children: a question instead of a
  /// pointer. The direct hint follows a little later.
  static const String questionHint = MapScript.questionHint;

  /// Time given to each verse when a song recording plays.
  static const Duration _verseLength = Duration(seconds: 6);

  late SceneAudioService _sceneAudio;
  late StoryAudioService _recordings;
  late StoryClipService _clips;
  late SpeechService _speech;
  late Narrator _narrator;
  late Narrator _hintNarrator;
  double _pitch = SpeechService.defaultPitch;
  double _hintPitch = SpeechService.defaultPitch;

  bool _active = true;
  bool _started = false;
  Timer? _hintTimer;
  Timer? _autoTimer;
  Timer? _directHintTimer;
  Completer<_Pick?>? _pickWaiter;
  StoryDock? _liveDock;
  Ask? _liveAsk;

  @override
  StoryPlayerState build() {
    _speech = ref.watch(speechServiceProvider);
    _sceneAudio = ref.watch(sceneAudioServiceProvider);
    _recordings = ref.watch(storyAudioServiceProvider);
    _clips = ref.watch(storyClipServiceProvider);
    _narrator = Narrator(
      (String text) => _speech.speak(text, pitch: _pitch),
      _speech.stop,
    );
    _hintNarrator = Narrator(
      (String text) => _speech.speak(text, pitch: _hintPitch),
      _speech.stop,
    );
    ref.onDispose(_shutDown);
    return StoryPlayerState(done: _entryMarks());
  }

  Set<String> _entryMarks() {
    final Story story = StoryScripts.of(run.story);
    return <String>{...story.chapters[run.chapter].entryMarks};
  }

  /// Starts the story once. Later calls are ignored (use [restart]).
  void start() {
    if (_started || !_active) return;
    _started = true;
    unawaited(_play());
  }

  /// Plays the story again from the chapter it started at.
  Future<void> restart() async {
    if (!_active) return;
    await _interrupt();
    state = StoryPlayerState(done: _entryMarks());
    _started = true;
    unawaited(_play());
  }

  /// The child touched option [optionId] of the current invitation.
  void pick(String optionId) {
    final Completer<_Pick?>? waiter = _pickWaiter;
    final StoryDock? dock = _liveDock;
    final Ask? ask = _liveAsk;
    if (!_active ||
        waiter == null ||
        waiter.isCompleted ||
        dock == null ||
        ask == null ||
        !dock.enabled) {
      return;
    }
    if (!dock.options.any((StoryOption o) => o.id == optionId)) return;
    if (dock.used.contains(optionId)) return;

    if (ask.mode == AskMode.sequence && ask.ordered) {
      final String expected = _expected(dock);
      if (optionId != expected) {
        // Never a mistake: point to the right picture.
        _showHint(ask, dock, expected);
        return;
      }
    }
    waiter.complete(_Pick(optionId, byChild: true));
  }

  // ------------------------------------------------------------ the story

  Future<void> _play() async {
    final int token = _narrator.begin();
    final Story story = StoryScripts.of(run.story);
    // A film with its own sound keeps the other ambience away.
    if (story.world != StoryWorld.prayerGarden && !story.id.hasSoundtrack) {
      unawaited(_sceneAudio.startAmbience());
    }
    for (final StoryChapter chapter in story.chapters.sublist(run.chapter)) {
      if (!await _execute(chapter.steps, token)) return;
    }
    if (!_narrator.isCurrent(token)) return;
    state = state.copyWith(finished: true, isSpeaking: false, clearDock: true);
    unawaited(_sceneAudio.duck(ducked: false));
    await ref.read(storyMemoryProvider.notifier).earn(story.id);
    await ref.read(storyHistoryProvider.notifier).record(story.id);
  }

  Future<bool> _execute(List<StoryStep> steps, int token) async {
    for (final StoryStep step in steps) {
      if (!_narrator.isCurrent(token)) return false;
      final bool ok = switch (step) {
        Say() => await _say(step, token),
        Pause() => await _narrator.wait(token, step.duration),
        SetScene() => _setScene(step.scene),
        Mark() => _mark(step.milestone),
        Ask() => await _ask(step, token),
        Branch() => await _execute(step.build(state.choices), token),
        Song() => await _sing(step, token),
        Recording() => await _listen(step, token),
        PlayClip() => await _clip(step, token),
      };
      if (!ok) return false;
    }
    return true;
  }

  bool _setScene(String scene) {
    state = state.copyWith(scene: scene);
    return true;
  }

  bool _mark(String milestone) {
    state = state.copyWith(done: <String>{...state.done, milestone});
    return true;
  }

  Future<bool> _say(Say step, int token) async {
    _pitch = step.speaker.pitch;
    state = state.copyWith(speaker: step.speaker);
    unawaited(_sceneAudio.duck(ducked: true));
    final bool ok = await _narrator.say(
      token,
      step.text,
      onSpeaking: (bool speaking) {
        if (_narrator.isCurrent(token)) {
          state = state.copyWith(isSpeaking: speaking);
        }
      },
    );
    if (ok) unawaited(_sceneAudio.duck(ducked: false));
    return ok;
  }

  // ----------------------------------------------------------------- asks

  Future<bool> _ask(Ask ask, int token) async {
    StoryDock dock = StoryDock(
      id: ask.id,
      options: ask.options,
      mode: ask.mode,
      hintOption: ask.glowsFromStart ? ask.options.first.id : null,
    );
    _liveAsk = ask;
    String lastPick = ask.options.first.id;

    while (true) {
      _liveDock = dock;
      state = state.copyWith(dock: dock);
      final _Pick? pick = await _waitForPick(ask, dock, token);
      if (pick == null || !_narrator.isCurrent(token)) return false;

      await _hintNarrator.cancel();
      if (ask.answer != null && pick.id != ask.answer) {
        dock = dock.copyWith(clearHint: true, enabled: false);
        _liveDock = dock;
        state = state.copyWith(dock: dock);
        unawaited(_sceneAudio.playChime());
        final List<StoryStep>? merry = ask.reactions[pick.id];
        if (merry != null && !await _execute(merry, token)) return false;
        dock = dock.copyWith(enabled: true);
        continue;
      }
      lastPick = pick.id;
      dock = dock.copyWith(
        used: <String>{...dock.used, pick.id},
        clearHint: true,
        enabled: false,
      );
      _liveDock = dock;
      state = state.copyWith(dock: dock);
      unawaited(_sceneAudio.playChime());

      final List<StoryStep>? reaction = ask.reactions[pick.id];
      if (reaction != null && !await _execute(reaction, token)) return false;

      final bool complete =
          ask.mode == AskMode.choose || dock.used.length >= ask.options.length;
      if (complete) break;
      dock = dock.copyWith(enabled: true);
    }

    _liveDock = null;
    _liveAsk = null;
    state = state.copyWith(
      clearDock: true,
      choices: <String, String>{
        ...state.choices,
        ask.id: ask.mode == AskMode.choose ? lastPick : 'done',
      },
    );
    return true;
  }

  String _expected(StoryDock dock) {
    return dock.options
        .firstWhere(
          (StoryOption o) => !dock.used.contains(o.id),
          orElse: () => dock.options.last,
        )
        .id;
  }

  Future<_Pick?> _waitForPick(Ask ask, StoryDock dock, int token) async {
    final Completer<_Pick?> waiter = _pickWaiter = Completer<_Pick?>();
    _cancelAskTimers();
    final String target = ask.answer ?? _expected(dock);
    // Read when the question opens, so a change made by a parent applies to the
    // next question and never to one that is already running.
    final AgeGroup age = ref.read(appSettingsProvider).ageGroup;
    _hintTimer = Timer(age.hintAfter, () {
      if (_narrator.isCurrent(token) && !waiter.isCompleted) {
        // No spoken question over a film that has its own voices.
        _showHint(
          ask,
          dock,
          target,
          question: age.asksQuestionFirst && !run.story.hasSoundtrack,
        );
      }
    });
    if (age.asksQuestionFirst) {
      _directHintTimer = Timer(age.hintAfter + AgeGroup.questionToDirect, () {
        if (_narrator.isCurrent(token) && !waiter.isCompleted) {
          _showHint(ask, dock, target);
        }
      });
    }
    _autoTimer = Timer(age.autoAfter, () {
      if (_narrator.isCurrent(token) && !waiter.isCompleted) {
        waiter.complete(_Pick(target, byChild: false));
      }
    });
    final _Pick? pick = await waiter.future;
    _cancelAskTimers();
    return pick;
  }

  void _showHint(
    Ask ask,
    StoryDock dock,
    String target, {
    bool question = false,
  }) {
    final StoryDock hinted = dock.copyWith(hintOption: target);
    _liveDock = hinted;
    state = state.copyWith(dock: hinted);
    final String? line = question ? questionHint : ask.hints[target];
    if (line == null) return;
    _hintPitch = ask.hintSpeaker.pitch;
    unawaited(_hintNarrator.cancel());
    final int hintToken = _hintNarrator.begin();
    unawaited(_hintNarrator.say(hintToken, line));
  }

  void _cancelAskTimers() {
    _hintTimer?.cancel();
    _directHintTimer?.cancel();
    _autoTimer?.cancel();
    _hintTimer = null;
    _directHintTimer = null;
    _autoTimer = null;
  }

  // ---------------------------------------------------- songs & recordings

  Future<bool> _sing(Song song, int token) async {
    state = state.copyWith(singing: true);
    unawaited(_sceneAudio.duck(ducked: true));
    // With a recording the verses are paced evenly over the scene changes.
    final List<Timer> pacing = <Timer>[];
    if (song.lineScenes.isNotEmpty &&
        await _recordings.isAvailable(song.recording)) {
      final int n = song.lineScenes.length;
      for (int i = 0; i < n; i++) {
        pacing.add(
          Timer(_verseLength * i, () {
            if (_narrator.isCurrent(token)) _setScene(song.lineScenes[i]);
          }),
        );
      }
    }
    final bool played = await _recordings.playToEnd(song.recording);
    for (final Timer t in pacing) {
      t.cancel();
    }
    if (!_narrator.isCurrent(token)) return false;
    if (!played) {
      // No recording is bundled yet: Lila recites the words as a rhyme.
      for (int i = 0; i < song.lines.length; i++) {
        if (i < song.lineScenes.length) _setScene(song.lineScenes[i]);
        if (!await _say(Say(Speaker.lila, song.lines[i]), token)) return false;
        if (!await _narrator.wait(token, const Duration(milliseconds: 250))) {
          return false;
        }
      }
    }
    state = state.copyWith(singing: false, isSpeaking: false);
    unawaited(_sceneAudio.duck(ducked: false));
    return true;
  }

  Future<bool> _clip(PlayClip step, int token) async {
    // The line is spoken while the clip plays; the story goes on when both end.
    final Say? line = step.say;
    final Future<bool> spoken = line == null
        ? Future<bool>.value(true)
        : _say(line, token);
    final bool played = await _clips.play(step.name);
    if (_narrator.isCurrent(token) && played) {
      state = state.copyWith(filmShown: true);
    }
    final bool ok = await spoken;
    return ok && _narrator.isCurrent(token);
  }

  Future<bool> _listen(Recording step, int token) async {
    // Everything else falls silent: no speech, no ambience, no touch task.
    _cancelAskTimers();
    await _hintNarrator.cancel();
    await _sceneAudio.stop();
    state = state.copyWith(silent: true, isSpeaking: false);
    final bool available = await _recordings.isAvailable(step.recording);
    if (!_narrator.isCurrent(token)) return false;
    final bool ok = available
        ? await _playRecording(step.recording, token)
        : await _narrator.wait(token, step.fallbackSilence);
    if (!ok) return false;
    state = state.copyWith(silent: false);
    return true;
  }

  Future<bool> _playRecording(String name, int token) async {
    await _recordings.playToEnd(name);
    return _narrator.isCurrent(token);
  }

  // -------------------------------------------------------------- cleanup

  Future<void> _interrupt() async {
    _cancelAskTimers();
    final Completer<_Pick?>? waiter = _pickWaiter;
    _pickWaiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.complete(null);
    _liveDock = null;
    _liveAsk = null;
    await _narrator.cancel();
    await _hintNarrator.cancel();
    await _recordings.stop();
    await _clips.release();
  }

  void _shutDown() {
    _active = false;
    _cancelAskTimers();
    final Completer<_Pick?>? waiter = _pickWaiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete(null);
    _narrator.dispose();
    _hintNarrator.dispose();
    unawaited(_recordings.stop());
    unawaited(_clips.release());
    unawaited(_sceneAudio.stop());
  }
}

class _Pick {
  const _Pick(this.id, {required this.byChild});

  final String id;

  /// False when Lila carried on because the child did not touch anything.
  final bool byChild;
}
