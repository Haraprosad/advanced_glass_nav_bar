import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Colour helpers shared by the theme and the debug contrast assertions.
abstract final class ColorUtils {
  /// Relative luminance per WCAG 2.1, used for contrast ratios.
  static double relativeLuminance(Color color) => color.computeLuminance();

  /// The WCAG contrast ratio between two opaque colours, from 1 to 21.
  static double contrastRatio(Color a, Color b) {
    final lumA = relativeLuminance(a);
    final lumB = relativeLuminance(b);
    final lighter = math.max(lumA, lumB);
    final darker = math.min(lumA, lumB);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Whether [foreground] on [background] clears the WCAG-AA bar for normal
  /// text (4.5:1).
  static bool meetsContrastAA(Color foreground, Color background) =>
      contrastRatio(foreground, background) >= 4.5;

  /// Composites a translucent [foreground] over an opaque [background].
  ///
  /// The bar's tint is translucent, so the colour a label is actually read
  /// against is this composite, not the tint alone.
  static Color composite(Color foreground, Color background) {
    final alpha = foreground.a;
    if (alpha >= 1) return foreground;
    if (alpha <= 0) return background;
    return Color.from(
      alpha: 1,
      red: foreground.r * alpha + background.r * (1 - alpha),
      green: foreground.g * alpha + background.g * (1 - alpha),
      blue: foreground.b * alpha + background.b * (1 - alpha),
    );
  }
}
