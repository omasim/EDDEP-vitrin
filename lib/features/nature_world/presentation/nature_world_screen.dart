import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/calm_loop.dart';
import '../../world_map/presentation/painting/map_sky_painter.dart';
import '../../world_map/presentation/widgets/lila_balloon.dart';
import '../../world_map/presentation/widgets/world_backdrop.dart';
import '../domain/nature_activity.dart';
import 'controllers/nature_world_controller.dart';
import 'providers/nature_world_providers.dart';
import 'widgets/activity_card.dart';

/// Allah'ın Güzel Dünyası: big picture cards, one per activity. Choosing a card
/// makes Lila introduce it aloud. The activities' inner experiences come later.
class NatureWorldScreen extends ConsumerStatefulWidget {
  const NatureWorldScreen({super.key});

  @override
  ConsumerState<NatureWorldScreen> createState() => _NatureWorldScreenState();
}

class _NatureWorldScreenState extends ConsumerState<NatureWorldScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(natureWorldControllerProvider.notifier).start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final NatureWorldState state = ref.watch(natureWorldControllerProvider);

    return Scaffold(
      backgroundColor: SkyPalette.morning.bottom,
      body: CalmLoop(
        builder: (BuildContext context, Animation<double> cycle, bool moving) {
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: WorldBackdrop(
                  palette: SkyPalette.morning,
                  cycle: cycle,
                  moving: moving,
                ),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) {
                    final bool wide = box.maxWidth > box.maxHeight * 1.1;
                    final double balloonH = wide
                        ? math.min(box.maxHeight * 0.5, box.maxWidth * 0.3)
                        : math.min(box.maxHeight * 0.2, box.maxWidth * 0.5);
                    final Widget balloon = LilaBalloon(
                      height: balloonH,
                      cycle: cycle,
                      moving: moving,
                      speaking: state.isSpeaking,
                      celebrations: state.selections,
                    );
                    final Widget cards = _Cards(
                      state: state,
                      cycle: cycle,
                      moving: moving,
                    );
                    return wide
                        ? Row(
                            children: <Widget>[
                              SizedBox(
                                width: box.maxWidth * 0.26,
                                child: Center(child: balloon),
                              ),
                              Expanded(child: cards),
                            ],
                          )
                        : Column(
                            children: <Widget>[
                              Expanded(child: cards),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: balloon,
                              ),
                            ],
                          );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Cards extends ConsumerWidget {
  const _Cards({
    required this.state,
    required this.cycle,
    required this.moving,
  });

  final NatureWorldState state;
  final Animation<double> cycle;
  final bool moving;

  static const double _gap = 16;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final int count = NatureActivity.values.length;
        final int columns = box.maxWidth > box.maxHeight * 1.1 ? 3 : 2;
        final int rows = (count / columns).ceil();
        final double size = math.max(
          80,
          math.min(
            (box.maxWidth - (columns + 1) * _gap) / columns,
            (box.maxHeight - (rows + 1) * _gap) / rows,
          ),
        );
        return Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(_gap / 2),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: _gap,
                runSpacing: _gap,
                children: <Widget>[
                  for (final NatureActivity activity in NatureActivity.values)
                    ActivityCard(
                      activity: activity,
                      size: size,
                      cycle: cycle,
                      moving: moving,
                      selected: state.selected == activity,
                      speaking: state.isSpeaking,
                      onTap: () => ref
                          .read(natureWorldControllerProvider.notifier)
                          .select(activity),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
