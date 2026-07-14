import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'glass_method_channel.dart';

/// Detects whether the host can render native Liquid Glass.
///
/// The answer cannot change while the app is running, so the probe is memoized:
/// the channel is hit at most once per process. Any failure — a missing plugin,
/// a non-iOS host, an old iOS — resolves to `false` and the bar quietly uses the
/// Flutter fallback.
abstract final class LiquidGlassSupport {
  static Future<bool>? _probe;
  static bool? _overrideForTesting;

  /// Whether the native path is available.
  static Future<bool> isSupported() {
    final override = _overrideForTesting;
    if (override != null) return Future<bool>.value(override);

    // Only iOS ships the native view, so every other host short-circuits
    // without ever touching the channel.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return Future<bool>.value(false);
    }

    return _probe ??= _query();
  }

  static Future<bool> _query() async {
    try {
      final supported = await GlassChannels.pluginChannel.invokeMethod<bool>(
        GlassChannels.isSupported,
      );
      return supported ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Forces the answer in tests. Pass `null` to restore the real probe.
  @visibleForTesting
  static void setOverride({required bool? value}) {
    _overrideForTesting = value;
    _probe = null;
  }
}
