import 'package:flutter/material.dart';

import '../../domain/story_world.dart';
import '../stages/ablution_stage.dart';
import '../stages/ezan_stage.dart';
import '../stages/kite_stage.dart';
import '../stages/prayer_stage.dart';
import '../stages/seed_stage.dart';
import '../stages/stage_common.dart';
import '../state/story_player_state.dart';

/// Draws the current picture of a story and remembers when each new element
/// appeared, so it can grow in gently.
class StoryStageView extends StatefulWidget {
  const StoryStageView({
    super.key,
    required this.story,
    required this.state,
    required this.cycle,
    required this.moving,
    this.film = const SizedBox.shrink(),
  });

  final StoryId story;
  final StoryPlayerState state;
  final Animation<double> cycle;
  final bool moving;

  /// The film clip, shown between the still and the drawn pictures.
  final Widget film;

  @override
  State<StoryStageView> createState() => _StoryStageViewState();
}

class _StoryStageViewState extends State<StoryStageView> {
  static const Duration _growTime = Duration(milliseconds: 1400);

  /// When each scene or milestone first appeared. Elements that were already
  /// there when the story opened count as fully grown.
  final Map<String, DateTime> _seen = <String, DateTime>{};

  @override
  void initState() {
    super.initState();
    final DateTime longAgo = DateTime.fromMillisecondsSinceEpoch(0);
    for (final String key in widget.state.done) {
      _seen[key] = longAgo;
    }
  }

  @override
  void didUpdateWidget(StoryStageView old) {
    super.didUpdateWidget(old);
    final DateTime now = DateTime.now();
    _seen.putIfAbsent(widget.state.scene, () => now);
    for (final String key in widget.state.done) {
      _seen.putIfAbsent(key, () => now);
    }
  }

  double _grow(String key) {
    final DateTime? at = _seen[key];
    if (at == null || !widget.moving) return 1;
    return (DateTime.now().difference(at).inMilliseconds /
            _growTime.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  /// A film with its own sound tells the story alone; its first picture waits
  /// beneath.
  Widget _filmOnly() => RepaintBoundary(
    child: Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          widget.story == StoryId.ball
              ? 'assets/images/park_poster.jpg'
              : 'assets/images/picnic_poster.jpg',
          fit: BoxFit.cover,
          gaplessPlayback: true,
        ),
        widget.film,
      ],
    ),
  );

  StagePainter _painter() {
    final StoryPlayerState s = widget.state;
    final double c = widget.cycle.value;
    final bool m = widget.moving;
    return switch (widget.story) {
      StoryId.seedAndFlower => SeedStagePainter(
        state: s,
        cycle: c,
        moving: m,
        grow: _grow,
      ),
      StoryId.kite => KiteStagePainter(
        state: s,
        cycle: c,
        moving: m,
        grow: _grow,
      ),
      StoryId.picnic ||
      StoryId.ball => throw StateError('This story is a film'),
      StoryId.ezan => EzanStagePainter(
        state: s,
        cycle: c,
        moving: m,
        grow: _grow,
      ),
      StoryId.ablution => AblutionStagePainter(
        state: s,
        cycle: c,
        moving: m,
        grow: _grow,
      ),
      StoryId.prayer => PrayerStagePainter(
        state: s,
        cycle: c,
        moving: m,
        grow: _grow,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (widget.story.hasSoundtrack) return _filmOnly();
    final Widget painted = AnimatedBuilder(
      animation: widget.cycle,
      builder: (BuildContext context, Widget? _) =>
          CustomPaint(size: Size.infinite, painter: _painter()),
    );
    if (widget.story != StoryId.seedAndFlower) {
      return RepaintBoundary(child: painted);
    }
    // The still and the film are one layer and the drawn pictures another, so
    // the pictures repainting every frame never redraw the live video texture.
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.asset(
                'assets/images/seed_meadow.png',
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
              widget.film,
            ],
          ),
        ),
        RepaintBoundary(child: painted),
      ],
    );
  }
}
