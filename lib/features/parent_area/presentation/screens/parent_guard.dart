import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../providers/parent_providers.dart';
import '../theme/parent_theme.dart';

/// Wraps every parent screen: it shows the plain parent theme, sends anyone
/// who did not pass the adult check back to the map, and closes the visit
/// when the parent area is left.
class ParentGuard extends ConsumerStatefulWidget {
  const ParentGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ParentGuard> createState() => _ParentGuardState();
}

class _ParentGuardState extends ConsumerState<ParentGuard> {
  late final ParentSession _session;

  @override
  void initState() {
    super.initState();
    // Read now: a provider cannot be read while the widget is being disposed.
    _session = ref.read(parentSessionProvider.notifier);
    _session.enter();
    if (!ref.read(parentSessionProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.map);
      });
    }
  }

  @override
  void dispose() {
    // The visit closes when the last parent screen is left (to the map, or to
    // replay a story), not when moving between parent screens.
    unawaited(
      Future<void>.microtask(() {
        try {
          _session.leave();
        } catch (_) {
          // The whole app was torn down; there is nothing left to close.
        }
      }),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool open = ref.watch(parentSessionProvider);
    return ParentTheme(
      child: open ? widget.child : const Scaffold(body: SizedBox.shrink()),
    );
  }
}
