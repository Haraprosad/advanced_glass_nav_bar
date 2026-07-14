# Contributing

Thanks for helping out.

## Folder map

- `lib/src/widgets/` — composition, gestures, accessibility. No blur math, no
  channel calls.
- `lib/src/layout/` — pure geometry. Deterministic, fully unit-tested, and free
  of any Flutter widget import. Both the native and fallback paths consume it,
  which is what stops them drifting apart.
- `lib/src/rendering/` — the Flutter fallback glass (painters, `BackdropFilter`).
- `lib/src/platform/` — everything iOS-native: capability probe, `UiKitView`,
  method channel. Degrades to the fallback on any error.
- `lib/src/theme/`, `enums/`, `models/` — plain data: `const` constructors,
  `copyWith`, `lerp`, value equality.
- `lib/src/animation/` — shared curves and the selection transition.

## Rules

- **One concept per file.**
- Nothing is added to the barrel (`lib/advanced_glass_nav_bar.dart`) that should
  not be public API.
- Public members get dartdoc **as they are written**, not afterwards.
- Tests are written alongside the code, not deferred.

## Gates

All of these must be green before a PR merges:

```sh
flutter analyze                                  # zero issues
dart format --set-exit-if-changed lib test example/lib
flutter test
dart pub publish --dry-run
```
