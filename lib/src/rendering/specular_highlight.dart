import 'package:flutter/widgets.dart';

/// Paints the bright sweep along a glass panel's top edge and the softer
/// bounce along its bottom edge.
///
/// This is the cue that reads as "thick, lit glass" rather than "blurred
/// rectangle", and it is the main thing separating the Flutter fallback from a
/// flat frosted box.
class SpecularHighlightPainter extends CustomPainter {
  /// Creates a specular highlight painter.
  const SpecularHighlightPainter({
    required this.borderRadius,
    this.intensity = 1,
  }) : assert(intensity >= 0, 'intensity cannot be negative');

  /// Clips the highlight to the panel's corners.
  final BorderRadius borderRadius;

  /// Scales the highlight's opacity. Zero draws nothing.
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0 || size.isEmpty) return;

    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    canvas
      ..save()
      ..clipRRect(rrect);

    // The lit top edge: brightest in the middle, fading to the corners.
    final topPaint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          const Color(0x00FFFFFF),
          const Color(0xFFFFFFFF).withValues(alpha: 0.55 * intensity),
          const Color(0x00FFFFFF),
        ],
        stops: const <double>[0.05, 0.5, 0.95],
      ).createShader(rect);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 1.2), topPaint);

    // The dimmer bounce off the bottom edge.
    final bottomPaint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          const Color(0x00FFFFFF),
          const Color(0xFFFFFFFF).withValues(alpha: 0.18 * intensity),
          const Color(0x00FFFFFF),
        ],
        stops: const <double>[0.2, 0.5, 0.8],
      ).createShader(rect);
    canvas
      ..drawRect(Rect.fromLTWH(0, size.height - 1, size.width, 1), bottomPaint)
      ..restore();
  }

  @override
  bool shouldRepaint(SpecularHighlightPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.intensity != intensity;
}
