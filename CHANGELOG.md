## 0.1.0

Initial release.

- `AdvancedGlassNavBar` with five label behaviors, including the headline
  `LabelBehavior.selectedTrailing`: icon-only when unselected, icon plus a
  width-animated trailing label inside a glass pill when selected.
- Grouped, composable theming (`surface`, `selection`, `label`, `icon`,
  `motion`) with `copyWith`, `lerp` and value equality, plus
  `GlassNavBarThemeData.fromColorScheme` for Material integration.
- Deterministic layout engine shared by the native and fallback render paths.
- Native iOS 26 Liquid Glass rendering, with graceful fallback everywhere else.
- Badges, pluggable selection indicators, glass action buttons, haptics and an
  `itemBuilder` escape hatch.
- Accessibility: semantic buttons with tap actions, keyboard activation,
  48x48 targets, text scaling and reduced-motion support.
- Zero runtime dependencies beyond the Flutter SDK.
