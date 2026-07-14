import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart' show ColorScheme;
import 'package:flutter/widgets.dart';

import 'glass_icon_style.dart';
import 'glass_label_style.dart';
import 'glass_motion.dart';
import 'glass_selection_style.dart';
import 'glass_surface_style.dart';

/// The complete visual specification of an `AdvancedGlassNavBar`.
///
/// Every sub-style carries its own defaults, so `const GlassNavBarThemeData()`
/// is already a good-looking bar. [accent] is the single knob most apps will
/// touch: it tints the selection indicator, the selected icon and the selected
/// label in one go.
///
/// {@tool snippet}
/// ```dart
/// const GlassNavBarThemeData(
///   accent: Color(0xFF00E5A0),
///   label: GlassLabelStyle(behavior: LabelBehavior.selectedTrailing),
/// )
/// ```
/// {@end-tool}
@immutable
class GlassNavBarThemeData {
  /// Creates a theme. Every argument is optional.
  const GlassNavBarThemeData({
    this.surface = const GlassSurfaceStyle(),
    this.selection = const GlassSelectionStyle(),
    this.label = const GlassLabelStyle(),
    this.icon = const GlassIconStyle(),
    this.motion = const GlassMotion(),
    this.accent = const Color(0xFF0A84FF),
    this.unselectedForeground = const Color(0xB3FFFFFF),
    this.height = 64,
    this.itemSpacing = 4,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  }) : assert(height > 0, 'height must be positive'),
       assert(itemSpacing >= 0, 'itemSpacing cannot be negative');

  /// Derives a theme from a Material [ColorScheme], so the bar sits naturally
  /// inside an existing Material app without any manual colour work.
  factory GlassNavBarThemeData.fromColorScheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return GlassNavBarThemeData(
      accent: scheme.primary,
      unselectedForeground: scheme.onSurface.withValues(alpha: 0.70),
      surface: GlassSurfaceStyle(
        tint: scheme.surface.withValues(alpha: isDark ? 0.30 : 0.55),
        borderColor: scheme.onSurface.withValues(alpha: isDark ? 0.18 : 0.10),
        shadows: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: isDark ? 0.45 : 0.18),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      selection: GlassSelectionStyle(
        fill: scheme.primary.withValues(alpha: isDark ? 0.26 : 0.18),
        borderColor: scheme.primary.withValues(alpha: 0.35),
      ),
    );
  }

  /// The bar's glass panel.
  final GlassSurfaceStyle surface;

  /// The selected item's indicator.
  final GlassSelectionStyle selection;

  /// Label typography and placement.
  final GlassLabelStyle label;

  /// Icon sizing and colour.
  final GlassIconStyle icon;

  /// Durations, curves and press feedback.
  final GlassMotion motion;

  /// The tint applied to the selection indicator and the selected item.
  final Color accent;

  /// The colour of unselected icons and labels.
  final Color unselectedForeground;

  /// The bar's content height, excluding margins and safe-area insets.
  final double height;

  /// Horizontal gap between adjacent items.
  final double itemSpacing;

  /// Padding between the panel's edge and the item row.
  final EdgeInsets padding;

  /// Returns a copy of this theme with the given fields replaced.
  GlassNavBarThemeData copyWith({
    GlassSurfaceStyle? surface,
    GlassSelectionStyle? selection,
    GlassLabelStyle? label,
    GlassIconStyle? icon,
    GlassMotion? motion,
    Color? accent,
    Color? unselectedForeground,
    double? height,
    double? itemSpacing,
    EdgeInsets? padding,
  }) {
    return GlassNavBarThemeData(
      surface: surface ?? this.surface,
      selection: selection ?? this.selection,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      motion: motion ?? this.motion,
      accent: accent ?? this.accent,
      unselectedForeground: unselectedForeground ?? this.unselectedForeground,
      height: height ?? this.height,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      padding: padding ?? this.padding,
    );
  }

  /// Linearly interpolates between two themes, so a theme swap can animate.
  static GlassNavBarThemeData lerp(
    GlassNavBarThemeData a,
    GlassNavBarThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return GlassNavBarThemeData(
      surface: GlassSurfaceStyle.lerp(a.surface, b.surface, t),
      selection: GlassSelectionStyle.lerp(a.selection, b.selection, t),
      label: GlassLabelStyle.lerp(a.label, b.label, t),
      icon: GlassIconStyle.lerp(a.icon, b.icon, t),
      motion: GlassMotion.lerp(a.motion, b.motion, t),
      accent: Color.lerp(a.accent, b.accent, t)!,
      unselectedForeground: Color.lerp(
        a.unselectedForeground,
        b.unselectedForeground,
        t,
      )!,
      height: lerpDouble(a.height, b.height, t)!,
      itemSpacing: lerpDouble(a.itemSpacing, b.itemSpacing, t)!,
      padding: EdgeInsets.lerp(a.padding, b.padding, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassNavBarThemeData &&
          other.surface == surface &&
          other.selection == selection &&
          other.label == label &&
          other.icon == icon &&
          other.motion == motion &&
          other.accent == accent &&
          other.unselectedForeground == unselectedForeground &&
          other.height == height &&
          other.itemSpacing == itemSpacing &&
          other.padding == padding;

  @override
  int get hashCode => Object.hash(
    surface,
    selection,
    label,
    icon,
    motion,
    accent,
    unselectedForeground,
    height,
    itemSpacing,
    padding,
  );
}
