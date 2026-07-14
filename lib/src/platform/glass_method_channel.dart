import 'package:flutter/services.dart';

/// The names shared with the iOS plugin.
///
/// Kept in one place so the Dart and Swift sides cannot drift.
abstract final class GlassChannels {
  /// The plugin's top-level channel.
  static const String plugin = 'advanced_glass_nav_bar';

  /// The platform view type registered by the iOS plugin.
  static const String barViewType = 'advanced_glass_nav_bar/native_bar';

  /// Per-view channel prefix; the view id is appended.
  static const String barViewChannelPrefix =
      'advanced_glass_nav_bar/native_bar_';

  /// Asks the host whether it can render Liquid Glass.
  static const String isSupported = 'isLiquidGlassSupported';

  /// Pushes new items or a new selection into a live native bar.
  static const String update = 'update';

  /// Sent from the host when the user taps an item.
  static const String tap = 'tap';

  /// The top-level channel instance.
  static const MethodChannel pluginChannel = MethodChannel(plugin);

  /// The channel for a native bar with the given [viewId].
  static MethodChannel barChannel(int viewId) =>
      MethodChannel('$barViewChannelPrefix$viewId');
}
