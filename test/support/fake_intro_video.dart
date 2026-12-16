import 'package:eddep/features/awakening_sky/domain/services/intro_video_playback.dart';
import 'package:flutter/widgets.dart';

/// Records what the scene asks the film to do.
class FakeIntroVideo implements IntroVideoPlayback {
  FakeIntroVideo({this.canPlay = true});

  final bool canPlay;
  final List<String> calls = <String>[];
  bool disposed = false;

  @override
  double get aspectRatio => 9 / 16;

  @override
  Future<bool> prepare() async {
    calls.add('prepare');
    return canPlay;
  }

  @override
  Widget buildView() => const SizedBox.expand();

  @override
  Future<void> playUntil(Duration until) async =>
      calls.add('playUntil:${until.inMilliseconds}');

  @override
  Future<void> playSegment(Duration from, Duration to) async =>
      calls.add('segment:${from.inMilliseconds}-${to.inMilliseconds}');

  @override
  Future<void> showFrame(Duration position) async =>
      calls.add('frame:${position.inMilliseconds}');

  @override
  Future<void> dispose() async => disposed = true;
}
