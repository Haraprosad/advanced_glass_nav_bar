import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../enums/label_behavior.dart';

/// Typography and placement of item labels.
@immutable
class GlassLabelStyle {
  /// Creates a label style.
  const GlassLabelStyle({
    this.behavior = LabelBehavior.selectedTrailing,
    this.selectedTextStyle,
    this.unselectedTextStyle,
    this.maxLines = 1,
    this.gap = 8,
    this.overflow = TextOverflow.ellipsis,
  }) : assert(maxLines > 0, 'maxLines must be positive'),
       assert(gap >= 0, 'gap cannot be negative');

  /// Where labels sit and when they appear.
  final LabelBehavior behavior;

  /// Text style for the selected item. Defaults to a semi-bold body style in
  /// the theme accent colour.
  final TextStyle? selectedTextStyle;

  /// Text style for unselected items. Defaults to the same size at a lower
  /// weight and opacity.
  final TextStyle? unselectedTextStyle;

  /// Maximum lines before the label ellipsizes.
  final int maxLines;

  /// Space between the icon and the label.
  final double gap;

  /// How an over-long label is truncated.
  final TextOverflow overflow;

  /// The style actually painted for the selected item.
  TextStyle effectiveSelectedTextStyle(Color accent) =>
      selectedTextStyle ??
      TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: accent,
        height: 1.1,
      );

  /// The style actually painted for unselected items.
  TextStyle effectiveUnselectedTextStyle(Color unselected) =>
      unselectedTextStyle ??
      TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: unselected,
        height: 1.1,
      );

  /// Returns a copy of this style with the given fields replaced.
  GlassLabelStyle copyWith({
    LabelBehavior? behavior,
    TextStyle? selectedTextStyle,
    TextStyle? unselectedTextStyle,
    int? maxLines,
    double? gap,
    TextOverflow? overflow,
  }) {
    return GlassLabelStyle(
      behavior: behavior ?? this.behavior,
      selectedTextStyle: selectedTextStyle ?? this.selectedTextStyle,
      unselectedTextStyle: unselectedTextStyle ?? this.unselectedTextStyle,
      maxLines: maxLines ?? this.maxLines,
      gap: gap ?? this.gap,
      overflow: overflow ?? this.overflow,
    );
  }

  /// Linearly interpolates between two label styles.
  static GlassLabelStyle lerp(GlassLabelStyle a, GlassLabelStyle b, double t) {
    if (identical(a, b)) return a;
    return GlassLabelStyle(
      behavior: t < 0.5 ? a.behavior : b.behavior,
      selectedTextStyle: TextStyle.lerp(
        a.selectedTextStyle,
        b.selectedTextStyle,
        t,
      ),
      unselectedTextStyle: TextStyle.lerp(
        a.unselectedTextStyle,
        b.unselectedTextStyle,
        t,
      ),
      maxLines: t < 0.5 ? a.maxLines : b.maxLines,
      gap: lerpDouble(a.gap, b.gap, t)!,
      overflow: t < 0.5 ? a.overflow : b.overflow,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassLabelStyle &&
          other.behavior == behavior &&
          other.selectedTextStyle == selectedTextStyle &&
          other.unselectedTextStyle == unselectedTextStyle &&
          other.maxLines == maxLines &&
          other.gap == gap &&
          other.overflow == overflow;

  @override
  int get hashCode => Object.hash(
    behavior,
    selectedTextStyle,
    unselectedTextStyle,
    maxLines,
    gap,
    overflow,
  );
}
