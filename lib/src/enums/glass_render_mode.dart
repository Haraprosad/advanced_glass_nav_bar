/// Selects which rendering backend draws the glass surface.
enum GlassRenderMode {
  /// Use native iOS 26 Liquid Glass when available, else the Flutter fallback.
  adaptive,

  /// Always attempt the native path; still degrades to the fallback if the
  /// platform view cannot be created.
  nativeOnly,

  /// Always draw with Flutter. Useful for golden tests and for a guaranteed
  /// identical look across every platform.
  flutterOnly,
}
