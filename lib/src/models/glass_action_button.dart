import 'package:flutter/widgets.dart';

/// A circular glass button placed beside the bar, e.g. back, search or more.
///
/// Action buttons are not destinations: they do not participate in selection
/// and never move the indicator.
@immutable
class GlassActionButton {
  /// Creates an action button.
  const GlassActionButton({
    required this.icon,
    required this.onPressed,
    this.semanticLabel,
    this.nativeSymbolName,
    this.tooltip,
    this.size,
  });

  /// The icon rendered inside the button.
  final Widget icon;

  /// Called when the button is tapped.
  final VoidCallback onPressed;

  /// The label announced to assistive technologies.
  final String? semanticLabel;

  /// The SF Symbol name used by the native iOS 26 path.
  final String? nativeSymbolName;

  /// Tooltip text shown on long-press and hover.
  final String? tooltip;

  /// Diameter override. Defaults to the bar's resolved height.
  final double? size;

  /// Returns a copy of this button with the given fields replaced.
  GlassActionButton copyWith({
    Widget? icon,
    VoidCallback? onPressed,
    String? semanticLabel,
    String? nativeSymbolName,
    String? tooltip,
    double? size,
  }) {
    return GlassActionButton(
      icon: icon ?? this.icon,
      onPressed: onPressed ?? this.onPressed,
      semanticLabel: semanticLabel ?? this.semanticLabel,
      nativeSymbolName: nativeSymbolName ?? this.nativeSymbolName,
      tooltip: tooltip ?? this.tooltip,
      size: size ?? this.size,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassActionButton &&
          other.icon == icon &&
          other.onPressed == onPressed &&
          other.semanticLabel == semanticLabel &&
          other.nativeSymbolName == nativeSymbolName &&
          other.tooltip == tooltip &&
          other.size == size;

  @override
  int get hashCode => Object.hash(
    icon,
    onPressed,
    semanticLabel,
    nativeSymbolName,
    tooltip,
    size,
  );
}
