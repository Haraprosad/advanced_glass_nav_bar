# advanced_glass_nav_bar

A widely-customizable Liquid Glass bottom navigation bar for Flutter, with
native iOS 26 rendering and a faithful Flutter fallback everywhere else.

Zero config gets you a good-looking bar. Every surface, colour, radius, curve
and layout metric is overridable — but always with a sensible default.

```dart
AdvancedGlassNavBar(
  items: const [
    GlassNavItem(icon: Icon(Icons.home_rounded), label: 'Home'),
    GlassNavItem(icon: Icon(Icons.search_rounded), label: 'Search'),
    GlassNavItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
  ],
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
)
```

## Features

- **The selected-trailing pill.** Unselected items are bare icons; the selected
  one grows a glass pill and reveals its label to the right. Ships as a built-in
  mode, not something you hand-roll.
- **Five label behaviors** — `selectedTrailing`, `alwaysTrailing`,
  `alwaysBelow`, `selectedBelow`, `iconOnly`.
- **Native iOS 26 Liquid Glass** via `UiKitView`, with an automatic, graceful
  fall back to Flutter rendering on any other platform or any native error.
- **Grouped, composable theming** — `surface`, `selection`, `label`, `icon` and
  `motion` sub-styles, each with `copyWith`, `lerp` and value equality.
- **Badges** (count and dot), **pluggable indicators** (pill, circle, underline,
  custom), **haptics**, and **glass action buttons**.
- **1–6+ items**, deterministic centring, and an `itemBuilder` escape hatch.
- **Accessible by default** — semantic buttons with tap actions, keyboard
  activation, ≥48×48 targets, text scaling to 200%, reduced-motion support.
- **Zero runtime dependencies** beyond the Flutter SDK.

## Install

```yaml
dependencies:
  advanced_glass_nav_bar: ^0.1.0
```

```dart
import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
```

## The selected-trailing recipe

This is the headline interaction, and it is one parameter:

```dart
AdvancedGlassNavBar(
  items: items,
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  labelBehavior: LabelBehavior.selectedTrailing,
)
```

Unselected items render icon-only. The selected item renders its icon with the
label to its right, wrapped by the glass pill. Switching selection collapses the
outgoing label's width to zero while the incoming one expands, with the pill
travelling in lock-step — all driven by a single animation value, so the pill
and the text can never fall out of sync. Labels are measured with a `TextPainter`
before the animation starts, so the pill's target width is known up front and
the text never pops.

## Theming

Every visual is grouped into a sub-style. Override only what you care about:

```dart
AdvancedGlassNavBar(
  items: items,
  currentIndex: _index,
  onTap: onTap,
  theme: const GlassNavBarThemeData(
    accent: Color(0xFF00E5A0),          // tints selection + selected icon/label
    surface: GlassSurfaceStyle(
      blurSigma: 30,
      saturation: 1.8,
      tint: Color(0x1FFFFFFF),
    ),
    selection: GlassSelectionStyle(
      shape: SelectionShape.pill,
      glowOpacity: 0.4,
    ),
    motion: GlassMotion(
      selectionDuration: Duration(milliseconds: 400),
    ),
  ),
)
```

To share one theme across a subtree, wrap it in a `GlassNavBarTheme`. To follow
an existing Material palette, seed it from your colour scheme:

```dart
GlassNavBarTheme(
  data: GlassNavBarThemeData.fromColorScheme(Theme.of(context).colorScheme),
  child: child,
)
```

`GlassNavBarThemeData` and every sub-style support `copyWith`, `lerp` and value
equality, so themes can be animated and compared cheaply.

## Layout

`NavBarSizing.floating` (the default) hugs the content and centres it.
`fullWidth` spans the constraints and spreads the slack evenly across items.
`fixedWidth` takes an explicit `width`. `alignment` is honoured explicitly in all
cases.

## Escape hatch

`itemBuilder` replaces item rendering entirely while the package keeps the glass
surface, indicator, gestures, semantics and animation. Drive your own visuals
from `state.selectionProgress` to stay in sync with the indicator:

```dart
AdvancedGlassNavBar(
  items: items,
  currentIndex: _index,
  onTap: onTap,
  itemBuilder: (context, item, state) => Opacity(
    opacity: 0.5 + 0.5 * state.selectionProgress,
    child: item.iconFor(selected: state.selected),
  ),
)
```

## Platform support

| Platform | Rendering |
| --- | --- |
| iOS 26+ | Native Liquid Glass (`UiKitView` + SwiftUI `glassEffect`) |
| iOS < 26 | Flutter fallback glass |
| Android | Flutter fallback glass |
| macOS | Flutter fallback glass |
| Web | Flutter fallback glass |
| Windows / Linux | Flutter fallback glass |

Native code ships only for iOS; every other platform is pure Dart. Pass
`nativeSymbolName` on a `GlassNavItem` to give the native path an SF Symbol.
`GlassRenderMode.flutterOnly` forces identical rendering everywhere, which is
what you want for golden tests.

## Accessibility

Items are semantic buttons carrying a tap action, selection state and label, so
screen-reader users can both focus *and* activate them. Keyboard activation,
≥48×48 tap targets, tooltips on icon-only items, 200% text scaling, and
`MediaQuery.disableAnimations` are all handled.

Contrast against glass depends on whatever your app paints behind the bar, so it
cannot be checked without your help. Pass `debugContrastBackdrop` with your real
backdrop colour to turn on a debug-only WCAG-AA check of the resolved label
colours.

## Example

A runnable gallery lives in [`example/`](example/): every label behavior,
indicator shape, sizing mode, accent, badges and action buttons, in light and
dark.

## License

MIT — see [LICENSE](LICENSE).
