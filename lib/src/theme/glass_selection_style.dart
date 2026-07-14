import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../enums/selection_shape.dart';

/// Builds a fully custom selection indicator.
///
/// [progress] runs `0..1` while the indicator travels between items, and
/// [bounds] is the indicator's resolved rect in the bar's coordinate space.
typedef SelectionIndicatorBuilder =
    Widget Function(BuildContext context, Rect bounds, double progress);

/// The look of the indicator that marks the selected item.
@immutable
class GlassSelectionStyle {
  /// Creates a selection style.
  const GlassSelectionStyle({
    this.shape = SelectionShape.pill,
    this.fill,
    this.blurSigma = 0,
    this.borderColor = const Color(0x40FFFFFF),
    this.borderWidth = 0.8,
    this.glowOpacity = 0.35,
    this.inset = const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.borderRadius,
    this.underlineThickness = 3,
    this.customBuilder,
  }) : assert(blurSigma >= 0, 'blurSigma cannot be negative'),
       assert(
         glowOpacity >= 0 && glowOpacity <= 1,
         'glowOpacity must be within 0..1',
       ),
       assert(
         shape != SelectionShape.custom || customBuilder != null,
         'SelectionShape.custom requires a customBuilder',
       );

  /// The indicator's geometry.
  final SelectionShape shape;

  /// The indicator's fill. Defaults to a translucent wash of the theme accent.
  final Color? fill;

  /// Blur applied behind the indicator, on top of the bar's own blur. Zero by
  /// default because the panel is already blurred; raise it for a "glass on
  /// glass" look.
  final double blurSigma;

  /// Colour of the indicator's hairline border.
  final Color borderColor;

  /// Width of the indicator's hairline border.
  final double borderWidth;

  /// Strength of the radial glow bloom behind the indicator. Zero disables it.
  final double glowOpacity;

  /// How far the indicator is inset from the item's cell on each side.
  final EdgeInsets inset;

  /// Padding between the indicator's edge and the item's content. This is what
  /// gives the `selectedTrailing` pill its breathing room.
  final EdgeInsets padding;

  /// Corner radius. Defaults to a full capsule for [SelectionShape.pill].
  final BorderRadius? borderRadius;

  /// Thickness of the bar drawn for [SelectionShape.underline].
  final double underlineThickness;

  /// Renders the indicator when [shape] is [SelectionShape.custom].
  final SelectionIndicatorBuilder? customBuilder;

  /// The fill actually painted, resolving [fill]'s default from [accent].
  Color effectiveFill(Color accent) => fill ?? accent.withValues(alpha: 0.22);

  /// The radius actually painted for a rect of the given [height].
  BorderRadius effectiveBorderRadius(double height) =>
      borderRadius ?? BorderRadius.circular(height / 2);

  /// Returns a copy of this style with the given fields replaced.
  GlassSelectionStyle copyWith({
    SelectionShape? shape,
    Color? fill,
    double? blurSigma,
    Color? borderColor,
    double? borderWidth,
    double? glowOpacity,
    EdgeInsets? inset,
    EdgeInsets? padding,
    BorderRadius? borderRadius,
    double? underlineThickness,
    SelectionIndicatorBuilder? customBuilder,
  }) {
    return GlassSelectionStyle(
      shape: shape ?? this.shape,
      fill: fill ?? this.fill,
      blurSigma: blurSigma ?? this.blurSigma,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      glowOpacity: glowOpacity ?? this.glowOpacity,
      inset: inset ?? this.inset,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      underlineThickness: underlineThickness ?? this.underlineThickness,
      customBuilder: customBuilder ?? this.customBuilder,
    );
  }

  /// Linearly interpolates between two selection styles.
  static GlassSelectionStyle lerp(
    GlassSelectionStyle a,
    GlassSelectionStyle b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return GlassSelectionStyle(
      shape: t < 0.5 ? a.shape : b.shape,
      fill: Color.lerp(a.fill, b.fill, t),
      blurSigma: lerpDouble(a.blurSigma, b.blurSigma, t)!,
      borderColor: Color.lerp(a.borderColor, b.borderColor, t)!,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      glowOpacity: lerpDouble(a.glowOpacity, b.glowOpacity, t)!,
      inset: EdgeInsets.lerp(a.inset, b.inset, t)!,
      padding: EdgeInsets.lerp(a.padding, b.padding, t)!,
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t),
      underlineThickness: lerpDouble(
        a.underlineThickness,
        b.underlineThickness,
        t,
      )!,
      customBuilder: t < 0.5 ? a.customBuilder : b.customBuilder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassSelectionStyle &&
          other.shape == shape &&
          other.fill == fill &&
          other.blurSigma == blurSigma &&
          other.borderColor == borderColor &&
          other.borderWidth == borderWidth &&
          other.glowOpacity == glowOpacity &&
          other.inset == inset &&
          other.padding == padding &&
          other.borderRadius == borderRadius &&
          other.underlineThickness == underlineThickness &&
          other.customBuilder == customBuilder;

  @override
  int get hashCode => Object.hash(
    shape,
    fill,
    blurSigma,
    borderColor,
    borderWidth,
    glowOpacity,
    inset,
    padding,
    borderRadius,
    underlineThickness,
    customBuilder,
  );
}
