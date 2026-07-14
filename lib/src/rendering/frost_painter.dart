import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Paints the fine, static grain that keeps a large blurred panel from looking
/// like flat plastic.
///
/// The grain is deterministic (seeded), so it never shimmers between frames and
/// golden tests stay stable.
class FrostPainter extends CustomPainter {
  /// Creates a frost painter.
  const FrostPainter({
    required this.opacity,
    required this.borderRadius,
    this.seed = 42,
    this.density = 0.5,
  }) : assert(opacity >= 0 && opacity <= 1, 'opacity must be within 0..1'),
       assert(density > 0, 'density must be positive');

  /// Strength of the grain.
  final double opacity;

  /// Clips the grain to the panel's corners.
  final BorderRadius borderRadius;

  /// Seeds the grain so it is stable across rebuilds.
  final int seed;

  /// Specks per 100 logical pixels squared.
  final double density;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0) return;

    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRRect(borderRadius.toRRect(rect));

    final random = math.Random(seed);
    final count = (size.width * size.height / 10000 * density * 100).round();
    final paint = Paint();

    for (var i = 0; i < count; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final radius = 0.3 + random.nextDouble() * 0.7;
      // Mix white and black specks so the grain reads on light and dark alike.
      final isLight = random.nextBool();
      paint.color =
          (isLight ? const Color(0xFFFFFFFF) : const Color(0xFF000000))
              .withValues(alpha: opacity * random.nextDouble());
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(FrostPainter oldDelegate) =>
      oldDelegate.opacity != opacity ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.seed != seed ||
      oldDelegate.density != density;
}
