import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/calm_loop.dart';
import '../domain/map_timeline.dart';
import '../domain/world.dart';
import 'controllers/world_map_controller.dart';
import 'painting/map_layout.dart';
import 'painting/map_sky_painter.dart';
import 'providers/world_map_providers.dart';
import 'widgets/island_button.dart';
import 'widgets/lila_balloon.dart';
import 'widgets/world_backdrop.dart';

/// The living fairy-tale map: three floating islands, and Lila's balloon that
/// carries the child to the chosen world.
class WorldMapScreen extends ConsumerStatefulWidget {
  const WorldMapScreen({super.key});

  @override
  ConsumerState<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends ConsumerState<WorldMapScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this);
  late final AnimationController _travel = AnimationController(vsync: this);

  bool _initialised = false;
  late bool _reduceMotion;

  /// Island the balloon last flew to; the flight path back reuses it.
  World? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;

    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final MapTimeline timeline = MapTimeline.of(reduceMotion: _reduceMotion);
    _fade.duration = timeline.fadeIn;
    _travel.duration = timeline.travel;
    _fade.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(worldMapControllerProvider.notifier)
          .start(reduceMotion: _reduceMotion);
    });
  }

  @override
  void dispose() {
    _fade.dispose();
    _travel.dispose();
    super.dispose();
  }

  void _onPhaseChanged(MapPhase? previous, MapPhase next) {
    switch (next) {
      case MapPhase.travelling:
        _route = ref.read(worldMapControllerProvider).destination;
        _travel.forward(from: 0);
      case MapPhase.arrived:
        _openWorld();
      case MapPhase.browsing:
        if (_travel.value > 0) _travel.reverse();
    }
  }

  Future<void> _openWorld() async {
    final WorldMapController controller = ref.read(
      worldMapControllerProvider.notifier,
    );
    final World? world = ref.read(worldMapControllerProvider).destination;
    if (world == null) return;

    await controller.suspend();
    if (!mounted) return;
    await context.push<void>(AppRoutes.classicLocationOf(world));
    if (!mounted) return;
    controller.resume();
  }

  @override
  Widget build(BuildContext context) {
    final WorldMapState state = ref.watch(worldMapControllerProvider);
    ref.listen<MapPhase>(
      worldMapControllerProvider.select((WorldMapState s) => s.phase),
      _onPhaseChanged,
    );

    return Scaffold(
      backgroundColor: SkyPalette.morning.bottom,
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
        child: CalmLoop(
          builder:
              (BuildContext context, Animation<double> cycle, bool moving) {
                return LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) {
                    final MapLayout layout = MapLayout.from(box.biggest);
                    return Stack(
                      children: <Widget>[
                        Positioned.fill(
                          child: WorldBackdrop(
                            palette: SkyPalette.morning,
                            cycle: cycle,
                            moving: moving,
                          ),
                        ),
                        for (final World world in World.values)
                          IslandButton(
                            world: world,
                            rect: layout.islands[world]!,
                            cycle: cycle,
                            moving: moving,
                            bobPhase: world.index / World.values.length,
                            selected: state.destination == world,
                            onTap: () => ref
                                .read(worldMapControllerProvider.notifier)
                                .selectWorld(world),
                          ),
                        _buildBalloon(layout, state, cycle, moving),
                      ],
                    );
                  },
                );
              },
        ),
      ),
    );
  }

  Widget _buildBalloon(
    MapLayout layout,
    WorldMapState state,
    Animation<double> cycle,
    bool moving,
  ) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_travel, cycle]),
      builder: (BuildContext context, Widget? child) {
        final World? route = _route;
        final double t = Curves.easeInOutCubic.transform(_travel.value);
        final Offset centre = route == null
            ? layout.balloonHome
            : layout.flightPoint(route, t);
        final double bob = moving && _travel.value == 0
            ? math.sin(2 * math.pi * cycle.value * 3) *
                  layout.balloonHeight *
                  0.02
            : 0;
        return Positioned(
          left: centre.dx - layout.balloonWidth / 2,
          top: centre.dy - layout.balloonHeight / 2 + bob,
          child: IgnorePointer(child: child),
        );
      },
      child: LilaBalloon(
        height: layout.balloonHeight,
        cycle: cycle,
        moving: moving,
        speaking: state.isSpeaking,
      ),
    );
  }
}
