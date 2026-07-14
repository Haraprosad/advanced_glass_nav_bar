import 'package:flutter/animation.dart';

/// The curves the bar animates along.
///
/// These are the defaults referenced by `GlassMotion`; they are exposed so you
/// can reuse the exact same feel in surrounding UI.
abstract final class NavBarCurves {
  /// The indicator's travel curve: a firm start with a soft, slightly
  /// overshooting settle, which is what gives Liquid Glass its weight.
  static const Cubic glassSpring = Cubic(0.2, 0.9, 0.2, 1);

  /// The label's width reveal. Starts a touch later than the pill so text
  /// never leads its own container.
  static const Cubic labelReveal = Cubic(0.35, 0, 0.15, 1);

  /// The press-down scale.
  static const Cubic press = Cubic(0.4, 0, 0.2, 1);
}
