/// The Dart-only plugin registrant for every platform except iOS.
///
/// Android, macOS, Windows, Linux and the web all render the bar with the
/// Flutter fallback, which needs no native code at all. Declaring this class as
/// their `dartPluginClass` is what lets the package claim real support for
/// those platforms while shipping native code only for iOS.
///
/// There is nothing to wire up, so [registerWith] intentionally does nothing.
abstract final class AdvancedGlassNavFallback {
  /// Called by the generated plugin registrant. No-op by design.
  static void registerWith([Object? registrar]) {}
}
