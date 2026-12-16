import 'package:flutter/widgets.dart';

/// Provides a slow looping clock (0..1) for calm ambient motion.
///
/// When the system asks for reduced motion the clock stays still and
/// `moving` is false; painters should then draw their resting pose.
class CalmLoop extends StatefulWidget {
  const CalmLoop({
    super.key,
    required this.builder,
    this.period = const Duration(seconds: 24),
  });

  final Widget Function(
    BuildContext context,
    Animation<double> cycle,
    bool moving,
  )
  builder;

  /// Length of one full loop. Ambient motion should use whole multiples of the
  /// clock so it repeats seamlessly.
  final Duration period;

  @override
  State<CalmLoop> createState() => _CalmLoopState();
}

class _CalmLoopState extends State<CalmLoop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller, !_reduceMotion);
}
