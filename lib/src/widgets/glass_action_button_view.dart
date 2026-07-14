import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';

import '../models/glass_action_button.dart';
import '../rendering/glass_surface.dart';
import '../theme/glass_nav_bar_theme_data.dart';

/// Renders a [GlassActionButton] as a circular glass puck.
class GlassActionButtonView extends StatefulWidget {
  /// Creates an action button view.
  const GlassActionButtonView({
    required this.action,
    required this.theme,
    required this.enableHaptics,
    super.key,
  });

  /// The action to render.
  final GlassActionButton action;

  /// The resolved theme; the button reuses the bar's surface and motion so the
  /// two read as the same material.
  final GlassNavBarThemeData theme;

  /// Whether a tap fires a light impact.
  final bool enableHaptics;

  @override
  State<GlassActionButtonView> createState() => _GlassActionButtonViewState();
}

class _GlassActionButtonViewState extends State<GlassActionButtonView> {
  bool _pressed = false;

  void _handleTap() {
    if (widget.enableHaptics) {
      unawaited(HapticFeedback.lightImpact());
    }
    widget.action.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final size = widget.action.size ?? theme.height;
    final label = widget.action.semanticLabel ?? widget.action.tooltip;

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _pressed ? theme.motion.pressScale : 1.0,
          duration: theme.motion.pressDuration,
          child: SizedBox(
            width: size,
            height: size,
            child: GlassSurface(
              style: theme.surface.copyWith(
                borderRadius: BorderRadius.circular(size / 2),
              ),
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: theme.icon.size,
                    color: theme.unselectedForeground,
                  ),
                  child: widget.action.icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
