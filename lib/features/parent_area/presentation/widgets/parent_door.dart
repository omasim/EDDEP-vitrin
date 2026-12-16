import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../providers/parent_providers.dart';
import 'adult_gate.dart';

/// A small, quiet symbol on the map that leads to the parent area.
///
/// A child cannot open it by accident: it needs a long press (about two
/// seconds, with a faint ring showing progress) and then the adult check.
class ParentDoor extends ConsumerStatefulWidget {
  const ParentDoor({super.key});

  static const Duration holdTime = Duration(seconds: 2);

  @override
  ConsumerState<ParentDoor> createState() => _ParentDoorState();
}

class _ParentDoorState extends ConsumerState<ParentDoor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: ParentDoor.holdTime,
  )..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _hold.reset();
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    if (!mounted) return;
    final bool adult = await showAdultGate(context);
    if (!adult || !mounted) return;
    ref.read(parentSessionProvider.notifier).open();
    unawaited(context.push<void>(AppRoutes.parent));
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: 'Ebeveyn alanı. Açmak için basılı tutun.',
      onLongPress: () => unawaited(_open()),
      child: ExcludeSemantics(
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) => _hold.forward(from: 0),
          onPointerUp: (_) => _hold.reset(),
          onPointerCancel: (_) => _hold.reset(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                AnimatedBuilder(
                  animation: _hold,
                  builder: (BuildContext context, Widget? _) => SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(
                      value: _hold.value,
                      strokeWidth: 2,
                      color: const Color(0x99FFFFFF),
                      backgroundColor: const Color(0x00000000),
                    ),
                  ),
                ),
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: Color(0x66FFFFFF),
                  shadows: <Shadow>[
                    Shadow(color: Color(0x66000000), blurRadius: 4),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
