import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/glass_surface_style.dart';
import 'frost_painter.dart';
import 'specular_highlight.dart';

/// The Flutter-rendered Liquid Glass panel.
///
/// Layer order, back to front: drop shadow, blurred + saturated backdrop, flat
/// tint, film gradient, frost grain, specular highlight, hairline border, and
/// finally [child].
///
/// The whole thing sits behind a [RepaintBoundary] and depends only on the
/// [style], so changing the selected index never re-rasterises the blur — only
/// the indicator and the labels above it repaint.
class GlassSurface extends StatelessWidget {
  /// Creates a glass panel.
  const GlassSurface({required this.style, required this.child, super.key});

  /// The panel's look.
  final GlassSurfaceStyle style;

  /// Content drawn on top of the glass.
  final Widget child;

  /// A colour matrix that scales saturation around the luma coefficients,
  /// leaving luminance untouched.
  static List<double> saturationMatrix(double s) {
    const lumR = 0.2126;
    const lumG = 0.7152;
    const lumB = 0.0722;
    final sr = (1 - s) * lumR;
    final sg = (1 - s) * lumG;
    final sb = (1 - s) * lumB;
    return <double>[
      sr + s, sg, sb, 0, 0, //
      sr, sg + s, sb, 0, 0, //
      sr, sg, sb + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  @override
  Widget build(BuildContext context) {
    final radius = style.borderRadius;

    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: style.shadows,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ui.ImageFilter.compose(
              outer: ui.ColorFilter.matrix(saturationMatrix(style.saturation)),
              inner: ui.ImageFilter.blur(
                sigmaX: style.blurSigma,
                sigmaY: style.blurSigma,
                tileMode: TileMode.decal,
              ),
            ),
            // The flat tint and the film gradient are separate layers: a single
            // BoxDecoration would drop the colour in favour of the gradient.
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: style.tint,
                borderRadius: radius,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: style.effectiveFilmGradient,
                  borderRadius: radius,
                  border: Border.all(
                    color: style.borderColor,
                    width: style.borderWidth,
                  ),
                ),
                child: CustomPaint(
                  painter: FrostPainter(
                    opacity: style.frostOpacity,
                    borderRadius: radius,
                  ),
                  foregroundPainter: style.showSpecularHighlight
                      ? SpecularHighlightPainter(borderRadius: radius)
                      : null,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
