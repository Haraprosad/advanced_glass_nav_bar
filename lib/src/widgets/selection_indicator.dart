import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../enums/selection_shape.dart';
import '../theme/glass_selection_style.dart';

/// The glass shape that marks the selected item.
///
/// It is positioned by the layout engine, not by the widget tree, so it can
/// travel independently of the items and stay perfectly in sync with the label
/// reveal — both are driven by the same animation value.
class SelectionIndicator extends StatelessWidget {
  /// Creates a selection indicator.
  const SelectionIndicator({
    required this.rect,
    required this.style,
    required this.accent,
    required this.progress,
    super.key,
  });

  /// Where to draw, in the bar's coordinate space.
  final Rect rect;

  /// The indicator's look.
  final GlassSelectionStyle style;

  /// The theme accent, used when [GlassSelectionStyle.fill] is null.
  final Color accent;

  /// The travel progress (`0..1`) between the previous and current item.
  final double progress;

  @override
  Widget build(BuildContext context) {
    if (style.shape == SelectionShape.none || rect.isEmpty) {
      return const SizedBox.shrink();
    }

    final custom = style.customBuilder;
    if (style.shape == SelectionShape.custom && custom != null) {
      return Positioned.fromRect(
        rect: rect,
        child: custom(context, rect, progress),
      );
    }

    final fill = style.effectiveFill(accent);
    final radius = switch (style.shape) {
      SelectionShape.circle => BorderRadius.all(
        Radius.circular(rect.shortestSide / 2),
      ),
      SelectionShape.underline => BorderRadius.all(
        Radius.circular(style.underlineThickness / 2),
      ),
      _ => style.effectiveBorderRadius(rect.height),
    };

    Widget indicator = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: style.borderWidth > 0
            ? Border.all(color: style.borderColor, width: style.borderWidth)
            : null,
        boxShadow: style.glowOpacity > 0
            ? <BoxShadow>[
                BoxShadow(
                  color: accent.withValues(alpha: style.glowOpacity * 0.5),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
    );

    // A second, smaller blur layer gives the "glass on glass" read. It is opt-in
    // because the panel underneath is already blurred.
    if (style.blurSigma > 0) {
      indicator = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: style.blurSigma,
            sigmaY: style.blurSigma,
          ),
          child: indicator,
        ),
      );
    }

    return Positioned.fromRect(
      rect: rect,
      child: IgnorePointer(child: RepaintBoundary(child: indicator)),
    );
  }
}
