import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../animation/nav_bar_curves.dart';

/// Durations, curves and press feedback for every animation in the bar.
///
/// A single controller drives the indicator, the label reveal and the icon
/// tint, so [selectionDuration] is the master timing knob.
@immutable
class GlassMotion {
  /// Creates a motion style.
  const GlassMotion({
    this.selectionDuration = const Duration(milliseconds: 340),
    this.selectionCurve = NavBarCurves.glassSpring,
    this.labelRevealCurve = NavBarCurves.labelReveal,
    this.pressDuration = const Duration(milliseconds: 120),
    this.pressScale = 0.92,
  }) : assert(
         pressScale > 0 && pressScale <= 1,
         'pressScale must be within 0..1',
       );

  /// How long the indicator takes to travel between items.
  final Duration selectionDuration;

  /// The curve the indicator travels along.
  final Curve selectionCurve;

  /// The curve the label's width reveal follows. Kept separate so the text can
  /// settle slightly after the pill, which reads as more "liquid".
  final Curve labelRevealCurve;

  /// How long the press-down scale takes.
  final Duration pressDuration;

  /// How far an item scales down while pressed. `1.0` disables the effect.
  final double pressScale;

  /// Motion with all animation removed, used when the platform requests
  /// reduced motion via `MediaQuery.disableAnimations`.
  static const GlassMotion none = GlassMotion(
    selectionDuration: Duration.zero,
    selectionCurve: Curves.linear,
    labelRevealCurve: Curves.linear,
    pressDuration: Duration.zero,
    pressScale: 1,
  );

  /// Returns [none] when [disableAnimations] is set, otherwise this motion.
  GlassMotion resolve({required bool disableAnimations}) =>
      disableAnimations ? none : this;

  /// Returns a copy of this motion with the given fields replaced.
  GlassMotion copyWith({
    Duration? selectionDuration,
    Curve? selectionCurve,
    Curve? labelRevealCurve,
    Duration? pressDuration,
    double? pressScale,
  }) {
    return GlassMotion(
      selectionDuration: selectionDuration ?? this.selectionDuration,
      selectionCurve: selectionCurve ?? this.selectionCurve,
      labelRevealCurve: labelRevealCurve ?? this.labelRevealCurve,
      pressDuration: pressDuration ?? this.pressDuration,
      pressScale: pressScale ?? this.pressScale,
    );
  }

  /// Linearly interpolates between two motion styles.
  static GlassMotion lerp(GlassMotion a, GlassMotion b, double t) {
    if (identical(a, b)) return a;
    return GlassMotion(
      selectionDuration: t < 0.5 ? a.selectionDuration : b.selectionDuration,
      selectionCurve: t < 0.5 ? a.selectionCurve : b.selectionCurve,
      labelRevealCurve: t < 0.5 ? a.labelRevealCurve : b.labelRevealCurve,
      pressDuration: t < 0.5 ? a.pressDuration : b.pressDuration,
      pressScale: lerpDouble(a.pressScale, b.pressScale, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassMotion &&
          other.selectionDuration == selectionDuration &&
          other.selectionCurve == selectionCurve &&
          other.labelRevealCurve == labelRevealCurve &&
          other.pressDuration == pressDuration &&
          other.pressScale == pressScale;

  @override
  int get hashCode => Object.hash(
    selectionDuration,
    selectionCurve,
    labelRevealCurve,
    pressDuration,
    pressScale,
  );
}
