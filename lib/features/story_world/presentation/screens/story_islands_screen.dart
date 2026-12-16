import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/art_stage.dart';
import '../../../awakening_sky/domain/services/intro_video_playback.dart';
import '../../../awakening_sky/domain/services/scene_audio_service.dart';
import '../../../awakening_sky/presentation/providers/awakening_sky_providers.dart';
import '../../domain/opening_journey_moments.dart';
import '../../domain/services/story_audio_service.dart';
import '../providers/story_providers.dart';
import '../widgets/map_sky.dart';
import 'story_map_screen.dart';

/// The opening journey: from the touched flower to the map of worlds, in one
/// cartoon without a cut.
///
/// A finger touches the flower, Lila jumps for joy and claps (applause),
/// dances through the forest (the opening song, when its recording is
/// bundled) and arrives under the floating islands. There the film rests on
/// Lila's greeting and the map of the four worlds ([StoryMapScreen], the
/// page the child chooses from) fades in over it, so the film flows into the
/// menu without a break. The film is then released.
///
/// If the film cannot play on this device, or with reduced motion, the map is
/// shown at once.
class StoryIslandsScreen extends ConsumerStatefulWidget {
  const StoryIslandsScreen({super.key});

  @override
  ConsumerState<StoryIslandsScreen> createState() => _StoryIslandsScreenState();
}

class _StoryIslandsScreenState extends ConsumerState<StoryIslandsScreen>
    with TickerProviderStateMixin {
  static const Color _cream = Color(0xFFFFF3DC);

  /// How long the map takes to appear over the resting film.
  static const Duration _mapFadeTime = Duration(milliseconds: 1400);

  /// The longest Lila waits for the song before she speaks.
  static const Duration _songWait = Duration(seconds: 20);

  late final AnimationController _veil;
  late final AnimationController _mapFade;

  bool _initialised = false;
  late bool _reduceMotion;
  late SceneAudioService _audio;
  late StoryAudioService _songs;
  bool _ready = false;
  bool _mapShown = false;
  bool _filmGone = false;
  Future<void>? _beforeIntroduction;
  Timer? _applauseTimer;
  Timer? _songTimer;
  Completer<void>? _songDone;

  @override
  void initState() {
    super.initState();
    _veil = AnimationController(
      vsync: this,
      duration: OpeningJourneyMoments.veil,
    );
    _mapFade = AnimationController(vsync: this, duration: _mapFadeTime);
    // The opening hands over in warm light: start in light and clear it as
    // soon as the film moves.
    _veil.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Resolved now: providers cannot be read while the widget is disposed.
    _audio = ref.read(sceneAudioServiceProvider);
    _songs = ref.read(storyAudioServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_boot());
    });
  }

  @override
  void dispose() {
    _applauseTimer?.cancel();
    _songTimer?.cancel();
    final Completer<void>? songDone = _songDone;
    if (songDone != null && !songDone.isCompleted) songDone.complete();
    unawaited(_songs.stop());
    unawaited(_audio.stop());
    _veil.dispose();
    _mapFade.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    if (_reduceMotion) {
      _showMapAtOnce();
      return;
    }
    final IntroVideoPlayback video = ref.read(journeyVideoPlaybackProvider);
    final bool ok = await video.prepare();
    if (!mounted) return;
    if (!ok) {
      _showMapAtOnce();
      return;
    }
    setState(() => _ready = true);
    await _playJourney(video);
    if (!mounted) return;

    // The map of the worlds fades in over Lila's greeting.
    _beforeIntroduction = _songFinished();
    setState(() => _mapShown = true);
    await _mapFade.forward(from: 0);
    if (!mounted) return;
    await _releaseFilm(video);
  }

  /// The flower touch, joy, applause, the forest run and the arrival, with no
  /// pause between them.
  Future<void> _playJourney(IntroVideoPlayback video) async {
    unawaited(_audio.startAmbience());
    _applauseTimer = Timer(OpeningJourneyMoments.applauseAt, () {
      unawaited(_audio.playApplause());
    });
    _songTimer = Timer(OpeningJourneyMoments.songAt, _startSong);

    final Future<void> forest = video.playSegment(
      Duration.zero,
      OpeningJourneyMoments.forestEnd,
    );
    unawaited(_veil.reverse());
    await forest;
    if (!mounted) return;

    // A swirl of light carries the forest into the sky: the film between the
    // two parts shows a game menu, which is never played.
    await _veil.forward(from: 0);
    if (!mounted) return;
    final Future<void> arrival = video.playSegment(
      OpeningJourneyMoments.islandsStart,
      OpeningJourneyMoments.islandsHold,
    );
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 150), () {
        if (mounted) unawaited(_veil.reverse());
      }),
    );
    await arrival;
  }

  void _startSong() {
    final Completer<void> done = _songDone = Completer<void>();
    unawaited(
      _songs.playToEnd(OpeningJourneyMoments.songRecording).whenComplete(() {
        if (!done.isCompleted) done.complete();
      }),
    );
  }

  void _showMapAtOnce() {
    _mapFade.value = 1;
    _veil.value = 0;
    _beforeIntroduction = null;
    setState(() {
      _mapShown = true;
      _filmGone = true;
    });
  }

  /// The map covers the film completely: stop the ambience and free the film.
  Future<void> _releaseFilm(IntroVideoPlayback video) async {
    unawaited(_audio.stop());
    setState(() => _filmGone = true);
    await video.dispose();
  }

  /// Lila waits for the song (when there is one) before she speaks.
  Future<void> _songFinished() async {
    await _songDone?.future.timeout(_songWait, onTimeout: () {});
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the auto-disposing services alive while the screen is open.
    ref.watch(sceneAudioServiceProvider);
    ref.watch(storyAudioServiceProvider);
    final IntroVideoPlayback video = ref.watch(journeyVideoPlaybackProvider);

    return Scaffold(
      backgroundColor: _cream,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          final Size size = box.biggest;
          // The film and the map are the same 9:16 page, so they line up
          // exactly while one fades into the other.
          double w = size.width;
          double h = w / ArtStage.aspect;
          if (h > size.height) {
            h = size.height;
            w = h * ArtStage.aspect;
          }
          final Rect frame = Rect.fromCenter(
            center: size.center(Offset.zero),
            width: w,
            height: h,
          );
          return Stack(
            children: <Widget>[
              if (!_filmGone) ...<Widget>[
                const Positioned.fill(child: MapSky()),
                Positioned.fromRect(
                  rect: frame,
                  // Its own layer: nothing above it may make the live video
                  // texture be redrawn.
                  child: RepaintBoundary(
                    child: ExcludeSemantics(
                      child: _ready ? video.buildView() : const SizedBox(),
                    ),
                  ),
                ),
              ],
              if (_mapShown)
                Positioned.fill(
                  // Keyed: the map must keep its state when the film above
                  // it is taken away, or Lila would introduce the worlds twice.
                  key: const ValueKey<String>('map'),
                  child: FadeTransition(
                    opacity: _mapFade,
                    child: StoryMapScreen(
                      beforeIntroduction: _beforeIntroduction,
                      onVisit: () {
                        unawaited(_songs.stop());
                        unawaited(_audio.stop());
                      },
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _veil,
                    builder: (BuildContext context, Widget? _) => ColoredBox(
                      color: _cream.withValues(alpha: 0.96 * _veil.value),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
