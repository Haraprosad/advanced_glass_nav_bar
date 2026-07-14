import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

/// The look of the bar's glass panel itself.
///
/// Every field has a default tuned to read as Liquid Glass over both light and
/// dark content, so you only override what you actually want to change.
@immutable
class GlassSurfaceStyle {
  /// Creates a surface style.
  const GlassSurfaceStyle({
    this.tint = const Color(0x1FFFFFFF),
    this.blurSigma = 24,
    this.saturation = 1.6,
    this.filmGradient,
    this.borderColor = const Color(0x33FFFFFF),
    this.borderWidth = 0.8,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.shadows = const <BoxShadow>[
      BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
    ],
    this.showSpecularHighlight = true,
    this.frostOpacity = 0.06,
  }) : assert(blurSigma >= 0, 'blurSigma cannot be negative'),
       assert(borderWidth >= 0, 'borderWidth cannot be negative'),
       assert(
         frostOpacity >= 0 && frostOpacity <= 1,
         'frostOpacity must be within 0..1',
       );

  /// A flat translucent colour laid over the blurred backdrop.
  final Color tint;

  /// Gaussian blur sigma applied to whatever is behind the bar.
  final double blurSigma;

  /// Backdrop saturation multiplier. `1.0` leaves colours untouched; values
  /// above `1` give the vivid, colour-bleeding look of real Liquid Glass.
  final double saturation;

  /// A subtle top-to-bottom gradient that sells the "film" of the glass.
  /// Defaults to a white-to-transparent wash when null.
  final Gradient? filmGradient;

  /// Colour of the hairline border.
  final Color borderColor;

  /// Width of the hairline border.
  final double borderWidth;

  /// Corner radius of the panel.
  final BorderRadius borderRadius;

  /// Drop shadows cast by the panel.
  final List<BoxShadow> shadows;

  /// Whether to draw the swept specular highlight along the top edge.
  final bool showSpecularHighlight;

  /// Opacity of the fine frost noise drawn over the panel.
  final double frostOpacity;

  /// The gradient actually painted, resolving [filmGradient]'s default.
  Gradient get effectiveFilmGradient =>
      filmGradient ??
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0x26FFFFFF), Color(0x0AFFFFFF)],
      );

  /// Returns a copy of this style with the given fields replaced.
  GlassSurfaceStyle copyWith({
    Color? tint,
    double? blurSigma,
    double? saturation,
    Gradient? filmGradient,
    Color? borderColor,
    double? borderWidth,
    BorderRadius? borderRadius,
    List<BoxShadow>? shadows,
    bool? showSpecularHighlight,
    double? frostOpacity,
  }) {
    return GlassSurfaceStyle(
      tint: tint ?? this.tint,
      blurSigma: blurSigma ?? this.blurSigma,
      saturation: saturation ?? this.saturation,
      filmGradient: filmGradient ?? this.filmGradient,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      shadows: shadows ?? this.shadows,
      showSpecularHighlight:
          showSpecularHighlight ?? this.showSpecularHighlight,
      frostOpacity: frostOpacity ?? this.frostOpacity,
    );
  }

  /// Linearly interpolates between two surface styles.
  static GlassSurfaceStyle lerp(
    GlassSurfaceStyle a,
    GlassSurfaceStyle b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return GlassSurfaceStyle(
      tint: Color.lerp(a.tint, b.tint, t)!,
      blurSigma: lerpDouble(a.blurSigma, b.blurSigma, t)!,
      saturation: lerpDouble(a.saturation, b.saturation, t)!,
      filmGradient: Gradient.lerp(a.filmGradient, b.filmGradient, t),
      borderColor: Color.lerp(a.borderColor, b.borderColor, t)!,
      borderWidth: lerpDouble(a.borderWidth, b.borderWidth, t)!,
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t)!,
      showSpecularHighlight: t < 0.5
          ? a.showSpecularHighlight
          : b.showSpecularHighlight,
      frostOpacity: lerpDouble(a.frostOpacity, b.frostOpacity, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassSurfaceStyle &&
          other.tint == tint &&
          other.blurSigma == blurSigma &&
          other.saturation == saturation &&
          other.filmGradient == filmGradient &&
          other.borderColor == borderColor &&
          other.borderWidth == borderWidth &&
          other.borderRadius == borderRadius &&
          listEquals(other.shadows, shadows) &&
          other.showSpecularHighlight == showSpecularHighlight &&
          other.frostOpacity == frostOpacity;

  @override
  int get hashCode => Object.hash(
    tint,
    blurSigma,
    saturation,
    filmGradient,
    borderColor,
    borderWidth,
    borderRadius,
    Object.hashAll(shadows),
    showSpecularHighlight,
    frostOpacity,
  );
}
