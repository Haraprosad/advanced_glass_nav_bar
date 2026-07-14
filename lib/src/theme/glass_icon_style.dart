import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Sizing and colouring of item icons.
@immutable
class GlassIconStyle {
  /// Creates an icon style.
  const GlassIconStyle({
    this.size = 24,
    this.selectedSize,
    this.selectedColor,
    this.unselectedColor,
  }) : assert(size > 0, 'size must be positive'),
       assert(
         selectedSize == null || selectedSize > 0,
         'selectedSize must be positive',
       );

  /// Icon size when unselected, and the fallback for [selectedSize].
  final double size;

  /// Icon size when selected. Defaults to [size], i.e. no growth.
  final double? selectedSize;

  /// Icon colour when selected. Defaults to the theme accent.
  final Color? selectedColor;

  /// Icon colour when unselected. Defaults to a muted foreground colour.
  final Color? unselectedColor;

  /// The size actually painted at the given [progress] (`0..1`), so the icon
  /// grows in step with the selection animation.
  double sizeAt(double progress) =>
      lerpDouble(size, selectedSize ?? size, progress)!;

  /// The colour actually painted at the given [progress] (`0..1`).
  Color colorAt(double progress, Color accent, Color unselected) => Color.lerp(
    unselectedColor ?? unselected,
    selectedColor ?? accent,
    progress,
  )!;

  /// Returns a copy of this style with the given fields replaced.
  GlassIconStyle copyWith({
    double? size,
    double? selectedSize,
    Color? selectedColor,
    Color? unselectedColor,
  }) {
    return GlassIconStyle(
      size: size ?? this.size,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedColor: selectedColor ?? this.selectedColor,
      unselectedColor: unselectedColor ?? this.unselectedColor,
    );
  }

  /// Linearly interpolates between two icon styles.
  static GlassIconStyle lerp(GlassIconStyle a, GlassIconStyle b, double t) {
    if (identical(a, b)) return a;
    return GlassIconStyle(
      size: lerpDouble(a.size, b.size, t)!,
      selectedSize: lerpDouble(a.selectedSize, b.selectedSize, t),
      selectedColor: Color.lerp(a.selectedColor, b.selectedColor, t),
      unselectedColor: Color.lerp(a.unselectedColor, b.unselectedColor, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassIconStyle &&
          other.size == size &&
          other.selectedSize == selectedSize &&
          other.selectedColor == selectedColor &&
          other.unselectedColor == unselectedColor;

  @override
  int get hashCode =>
      Object.hash(size, selectedSize, selectedColor, unselectedColor);
}
