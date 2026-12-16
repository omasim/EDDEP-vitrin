import 'dart:async';

/// Cancellable sequencing of Lila's speech and pauses.
///
/// Every sequence starts with [begin], which cancels whatever ran before and
/// returns a token. Steps take that token and report `false` once it is no
/// longer current (the sequence was replaced, cancelled or disposed), so a
/// caller can simply stop.
///
/// Speech is injected as functions so this helper stays independent of any
/// particular text-to-speech implementation.
class Narrator {
  Narrator(this._speak, this._stopSpeaking);

  final Future<bool> Function(String text) _speak;
  final Future<void> Function() _stopSpeaking;

  int _epoch = 0;
  bool _disposed = false;
  Timer? _timer;
  Completer<void>? _completer;

  /// Starts a new sequence, cancelling the previous one.
  int begin() {
    _cancelPending();
    return ++_epoch;
  }

  bool isCurrent(int token) => !_disposed && token == _epoch;

  /// Cancels the running sequence and interrupts speech.
  Future<void> cancel() {
    _epoch++;
    _cancelPending();
    return _stopSpeaking();
  }

  /// Cancellable pause. Returns false if [token] is no longer current.
  Future<bool> wait(int token, Duration duration) async {
    if (!isCurrent(token)) return false;
    if (duration <= Duration.zero) return true;
    final Completer<void> completer = _completer = Completer<void>();
    _timer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future;
    return isCurrent(token);
  }

  /// Speaks [text]. If no voice is available the sentence keeps a natural
  /// duration so the flow is unchanged. [onSpeaking] mirrors the talking
  /// state (for Lila's mouth). Returns false if [token] stopped being current.
  Future<bool> say(
    int token,
    String text, {
    void Function(bool speaking)? onSpeaking,
  }) async {
    if (!isCurrent(token)) return false;
    onSpeaking?.call(true);
    final Stopwatch spoken = Stopwatch()..start();
    final bool didSpeak = await _speak(text);
    if (!isCurrent(token)) return false;
    if (!didSpeak) {
      final Duration natural = Duration(milliseconds: 1200 + text.length * 70);
      final Duration remaining = natural - spoken.elapsed;
      if (remaining > Duration.zero && !await wait(token, remaining)) {
        return false;
      }
    }
    onSpeaking?.call(false);
    return true;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _cancelPending();
    unawaited(_stopSpeaking());
  }

  void _cancelPending() {
    _timer?.cancel();
    _timer = null;
    final Completer<void>? completer = _completer;
    _completer = null;
    if (completer != null && !completer.isCompleted) completer.complete();
  }
}
