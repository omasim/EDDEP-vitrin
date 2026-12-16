import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/settings/settings_providers.dart';
import '../features/parent_area/presentation/providers/parent_providers.dart';
import '../features/story_world/domain/story_completion.dart';
import '../features/story_world/presentation/providers/story_providers.dart';

/// Wraps the whole app with two quiet, parent-controlled behaviours:
///
/// * the parents' "reduce motion" setting is added to the system setting, so
///   every screen that respects reduced motion respects it;
/// * finished stories are handed to the notification centre, which delivers
///   notifications only when the app goes to the background, never while a
///   child is using it.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A notification that fired while the app was closed is remembered as
    // delivered; one that has not fired yet is withdrawn.
    unawaited(ref.read(notificationCenterProvider).appForegrounded());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final NotificationCenter center = ref.read(notificationCenterProvider);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        unawaited(center.appBackgrounded());
      case AppLifecycleState.resumed:
        unawaited(center.appForegrounded());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<StoryCompletion>>(storyHistoryProvider, (
      List<StoryCompletion>? previous,
      List<StoryCompletion> next,
    ) {
      final int before = previous?.length ?? 0;
      if (next.length > before) {
        unawaited(
          ref.read(notificationCenterProvider).storyCompleted(next.last),
        );
      }
    });

    final bool reduce = ref.watch(
      appSettingsProvider.select((s) => s.reduceMotion),
    );
    final MediaQueryData media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: media.disableAnimations || reduce,
      ),
      child: widget.child,
    );
  }
}
