import 'package:flutter/widgets.dart';

import '../models/glass_badge.dart';

/// Renders a [GlassBadge] over an item's icon.
class GlassBadgeView extends StatelessWidget {
  /// Creates a badge view.
  const GlassBadgeView({
    required this.badge,
    required this.defaultColor,
    super.key,
  });

  /// The badge to render.
  final GlassBadge badge;

  /// Background colour used when the badge does not specify one.
  final Color defaultColor;

  @override
  Widget build(BuildContext context) {
    final custom = badge.custom;
    if (custom != null) return custom;

    final background = badge.color ?? defaultColor;

    if (badge.isDot) {
      return Semantics(
        label: 'New',
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x66000000), width: 0.5),
          ),
        ),
      );
    }

    final text = badge.displayText;
    return Semantics(
      label: '$text new items',
      child: Container(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(9)),
          border: Border.all(color: const Color(0x33000000), width: 0.5),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          textAlign: TextAlign.center,
          // The count must stay legible and must never resize the icon cell,
          // so it opts out of text scaling.
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: badge.textColor ?? const Color(0xFFFFFFFF),
            fontSize: 10,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
