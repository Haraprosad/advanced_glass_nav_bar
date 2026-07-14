import 'package:flutter/widgets.dart';

import '../enums/label_behavior.dart';
import '../models/glass_nav_item.dart';
import '../theme/glass_nav_bar_theme_data.dart';
import 'glass_badge_view.dart';

/// Renders the contents of a single item for a given [LabelBehavior].
///
/// This widget draws only the icon, label and badge. The cell it lives in, the
/// hit target, the semantics and the selection indicator are all owned by
/// `AdvancedGlassNavBar`.
class NavBarItemView extends StatelessWidget {
  /// Creates an item view.
  const NavBarItemView({
    required this.item,
    required this.theme,
    required this.progress,
    super.key,
  }) : assert(progress >= 0 && progress <= 1, 'progress must be within 0..1');

  /// The item to render.
  final GlassNavItem item;

  /// The resolved theme.
  final GlassNavBarThemeData theme;

  /// How selected the item is, from `0` to `1`. Drives the icon tint, the icon
  /// size and the label reveal in one value, which is what keeps the label and
  /// the indicator moving together.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final behavior = theme.label.behavior;
    final icon = _buildIcon(context);

    if (!behavior.showsLabel) return icon;

    // A label that only appears on selection reveals along the axis it is laid
    // out on; a label that is always present is simply tinted.
    final reveal = behavior.revealsOnSelection
        ? theme.motion.labelRevealCurve.transform(progress)
        : 1.0;

    final label = _buildLabel(context);

    if (behavior.isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          icon,
          // ClipRect + widthFactor animates the label's *width* from zero
          // without ever re-laying-out the text, so it cannot re-wrap or pop
          // mid-flight the way an AnimatedSize would.
          ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: reveal,
              child: Opacity(
                opacity: reveal,
                child: Padding(
                  padding: EdgeInsets.only(left: theme.label.gap),
                  child: label,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        icon,
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: reveal,
            child: Opacity(
              opacity: reveal,
              child: Padding(
                padding: EdgeInsets.only(top: theme.label.gap),
                child: label,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(BuildContext context) {
    final size = theme.icon.sizeAt(progress);
    final color = theme.icon.colorAt(
      progress,
      theme.accent,
      theme.unselectedForeground,
    );

    final glyph = IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: item.iconFor(selected: progress >= 0.5),
    );

    final badge = item.badge;
    final icon = badge == null
        ? glyph
        : Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              glyph,
              Positioned(
                top: -4,
                right: -6,
                child: GlassBadgeView(badge: badge, defaultColor: theme.accent),
              ),
            ],
          );

    return SizedBox(
      width: theme.icon.size,
      height: theme.icon.size,
      child: Center(child: icon),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final style = TextStyle.lerp(
      theme.label.effectiveUnselectedTextStyle(theme.unselectedForeground),
      theme.label.effectiveSelectedTextStyle(theme.accent),
      progress,
    );

    return Text(
      item.label,
      style: style,
      maxLines: theme.label.maxLines,
      overflow: theme.label.overflow,
      softWrap: false,
    );
  }
}
