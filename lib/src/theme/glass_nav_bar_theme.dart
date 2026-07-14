import 'package:flutter/widgets.dart';

import 'glass_nav_bar_theme_data.dart';

/// Shares one [GlassNavBarThemeData] with every glass nav bar beneath it.
///
/// {@tool snippet}
/// ```dart
/// GlassNavBarTheme(
///   data: const GlassNavBarThemeData(accent: Color(0xFF00E5A0)),
///   child: MyApp(),
/// )
/// ```
/// {@end-tool}
///
/// To follow an existing Material palette, seed the data from the ambient
/// colour scheme:
///
/// {@tool snippet}
/// ```dart
/// GlassNavBarTheme(
///   data: GlassNavBarThemeData.fromColorScheme(Theme.of(context).colorScheme),
///   child: child,
/// )
/// ```
/// {@end-tool}
class GlassNavBarTheme extends InheritedWidget {
  /// Creates a theme scope.
  const GlassNavBarTheme({required this.data, required super.child, super.key});

  /// The theme applied to descendant bars.
  final GlassNavBarThemeData data;

  /// The theme in scope at [context], or the built-in defaults when no
  /// [GlassNavBarTheme] is present. Never throws.
  static GlassNavBarThemeData of(BuildContext context) =>
      maybeOf(context) ?? const GlassNavBarThemeData();

  /// The theme in scope at [context], or `null` when there is no
  /// [GlassNavBarTheme] ancestor.
  static GlassNavBarThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassNavBarTheme>()?.data;

  @override
  bool updateShouldNotify(GlassNavBarTheme oldWidget) => data != oldWidget.data;
}
