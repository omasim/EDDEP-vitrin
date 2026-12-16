import 'package:flutter/material.dart';

/// Fades the edges of [child] to transparent where it does not reach the edge
/// of the screen, so a picture never looks boxed in or cropped.
class FeatheredFrame extends StatelessWidget {
  const FeatheredFrame({
    super.key,
    required this.horizontal,
    required this.vertical,
    required this.child,
  });

  final bool horizontal;
  final bool vertical;
  final Widget child;

  static ShaderMask _mask(Widget child, Alignment begin, Alignment end) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect rect) => LinearGradient(
        begin: begin,
        end: end,
        colors: const <Color>[
          Color(0x00FFFFFF),
          Color(0xFFFFFFFF),
          Color(0xFFFFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: const <double>[0, 0.07, 0.93, 1],
      ).createShader(rect),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget result = child;
    if (horizontal) {
      result = _mask(result, Alignment.centerLeft, Alignment.centerRight);
    }
    if (vertical) {
      result = _mask(result, Alignment.topCenter, Alignment.bottomCenter);
    }
    return result;
  }
}

/// Where a full-page illustration sits on the screen, with helpers to place
/// widgets relative to the picture.
class ArtFrame {
  const ArtFrame(this.rect, {Rect? screen}) : screen = screen ?? rect;

  final Rect rect;

  /// The visible screen. It is smaller than [rect] when the picture is cropped
  /// a little at the top and bottom to fill the width.
  final Rect screen;

  /// A rectangle given as fractions (0..1) of the picture.
  Rect rel(double left, double top, double right, double bottom) {
    return Rect.fromLTRB(
      rect.left + rect.width * left,
      rect.top + rect.height * top,
      rect.left + rect.width * right,
      rect.top + rect.height * bottom,
    );
  }
}

/// Shows a full-page, 9:16 illustration as the scene's backdrop, whole and
/// uncropped in portrait and landscape. The rest of the screen is filled with
/// a soft gradient sampled from the picture's own edge colours.
///
/// The illustration is scenery only. Interactive things are real widgets that
/// [builder] places on top, positioned with [ArtFrame.rel].
class ArtStage extends StatelessWidget {
  const ArtStage({
    super.key,
    required this.asset,
    required this.edgeColors,
    required this.builder,
    this.fillWidth = false,
  });

  /// Bars narrower than this share of the width are closed by cropping the
  /// picture a little at the top and bottom instead.
  static const double fillTolerance = 0.2;

  /// Where a picture of [ratio] (width / height) sits on a screen of [size]:
  /// whole, or, with [fillWidth] and a small difference in shape, filling the
  /// width (a few percent cropped at the top and bottom).
  static Rect fit(Size size, double ratio, {bool fillWidth = false}) {
    double w = size.width;
    double h = w / ratio;
    if (h > size.height) {
      final double wholeWidth = size.height * ratio;
      if (!fillWidth || size.width - wholeWidth > size.width * fillTolerance) {
        h = size.height;
        w = wholeWidth;
      }
    }
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: w,
      height: h,
    );
  }

  /// Width / height of the bundled page illustrations (941 × 1672).
  static const double aspect = 941 / 1672;

  /// Heights (fractions) at which [edgeColors] were sampled.
  static const List<double> edgeStops = <double>[
    0.03,
    0.15,
    0.3,
    0.45,
    0.6,
    0.75,
    0.9,
    0.98,
  ];

  final String asset;

  /// Fills the width when the screen is only a little wider than the picture.
  final bool fillWidth;

  /// Eight colours sampled along the picture's left and right edges.
  final List<Color> edgeColors;
  final Widget Function(BuildContext context, ArtFrame frame) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final Size size = box.biggest;
        final Rect rect = fit(size, aspect, fillWidth: fillWidth);
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: edgeColors,
                    stops: edgeStops,
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: rect,
              child: ExcludeSemantics(
                child: FeatheredFrame(
                  horizontal: rect.width < size.width - 1,
                  vertical: rect.height < size.height - 1,
                  child: Image.asset(asset, fit: BoxFit.fill),
                ),
              ),
            ),
            Positioned.fill(
              child: builder(
                context,
                ArtFrame(rect, screen: Offset.zero & size),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A real, accessible touch area placed over part of an illustration (for
/// example over a portal that is painted into the picture).
class ArtHotspot extends StatelessWidget {
  const ArtHotspot({
    super.key,
    required this.rect,
    required this.label,
    required this.onTap,
    this.glow,
    this.radius = 28,
  });

  final Rect rect;

  /// Screen-reader name.
  final String label;
  final VoidCallback onTap;

  /// When set, a soft glow of this animation's value (0..1) breathes over the
  /// area to show it can be touched.
  final Animation<double>? glow;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: rect,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: glow == null
              ? const SizedBox.expand()
              : AnimatedBuilder(
                  animation: glow!,
                  builder: (BuildContext context, Widget? _) {
                    final double t = Curves.easeInOut.transform(glow!.value);
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(
                              0xFFFFE9A8,
                            ).withValues(alpha: 0.10 + 0.22 * t),
                            blurRadius: 16 + 14 * t,
                            spreadRadius: 1 + 3 * t,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
