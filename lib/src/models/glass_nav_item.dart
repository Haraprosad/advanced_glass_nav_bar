import 'package:flutter/widgets.dart';

import 'glass_badge.dart';

/// One destination in an `AdvancedGlassNavBar`.
///
/// {@tool snippet}
/// ```dart
/// const GlassNavItem(
///   icon: Icon(Icons.home_outlined),
///   selectedIcon: Icon(Icons.home_rounded),
///   label: 'Home',
///   nativeSymbolName: 'house.fill',
/// )
/// ```
/// {@end-tool}
@immutable
class GlassNavItem {
  /// Creates a navigation destination.
  const GlassNavItem({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.semanticLabel,
    this.nativeSymbolName,
    this.badge,
    this.tooltip,
  });

  /// The icon shown when the item is not selected. Any widget is allowed.
  final Widget icon;

  /// An optional distinct icon for the selected state. Falls back to [icon].
  final Widget? selectedIcon;

  /// The label text. Also used for semantics and tooltips unless overridden.
  final String label;

  /// Overrides [label] for screen readers when the visible text differs from
  /// the accessible intent.
  final String? semanticLabel;

  /// The SF Symbol name used by the native iOS 26 path, e.g. `'house.fill'`.
  ///
  /// Ignored by the Flutter fallback, which renders [icon] instead.
  final String? nativeSymbolName;

  /// An optional badge drawn over the icon.
  final GlassBadge? badge;

  /// Tooltip text. Defaults to [label] for icon-only presentations.
  final String? tooltip;

  /// The label announced to assistive technologies.
  String get effectiveSemanticLabel => semanticLabel ?? label;

  /// The icon to render for the given selection state.
  Widget iconFor({required bool selected}) =>
      selected ? (selectedIcon ?? icon) : icon;

  /// Returns a copy of this item with the given fields replaced.
  GlassNavItem copyWith({
    Widget? icon,
    Widget? selectedIcon,
    String? label,
    String? semanticLabel,
    String? nativeSymbolName,
    GlassBadge? badge,
    String? tooltip,
  }) {
    return GlassNavItem(
      icon: icon ?? this.icon,
      selectedIcon: selectedIcon ?? this.selectedIcon,
      label: label ?? this.label,
      semanticLabel: semanticLabel ?? this.semanticLabel,
      nativeSymbolName: nativeSymbolName ?? this.nativeSymbolName,
      badge: badge ?? this.badge,
      tooltip: tooltip ?? this.tooltip,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassNavItem &&
          other.icon == icon &&
          other.selectedIcon == selectedIcon &&
          other.label == label &&
          other.semanticLabel == semanticLabel &&
          other.nativeSymbolName == nativeSymbolName &&
          other.badge == badge &&
          other.tooltip == tooltip;

  @override
  int get hashCode => Object.hash(
    icon,
    selectedIcon,
    label,
    semanticLabel,
    nativeSymbolName,
    badge,
    tooltip,
  );
}
