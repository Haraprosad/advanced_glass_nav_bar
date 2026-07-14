import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GlassNavBarThemeData', () {
    test('copyWith replaces exactly the fields it is given', () {
      const base = GlassNavBarThemeData();
      final copy = base.copyWith(
        accent: const Color(0xFF00FF00),
        height: 80,
        itemSpacing: 12,
        unselectedForeground: const Color(0xFF123456),
        padding: const EdgeInsets.all(4),
      );

      expect(copy.accent, const Color(0xFF00FF00));
      expect(copy.height, 80);
      expect(copy.itemSpacing, 12);
      expect(copy.unselectedForeground, const Color(0xFF123456));
      expect(copy.padding, const EdgeInsets.all(4));

      // Untouched sub-styles are preserved by identity.
      expect(copy.surface, base.surface);
      expect(copy.selection, base.selection);
      expect(copy.motion, base.motion);
    });

    test('copyWith with no arguments is a no-op', () {
      const base = GlassNavBarThemeData();
      expect(base.copyWith(), base);
    });

    test('lerp interpolates at 0, 0.5 and 1', () {
      const a = GlassNavBarThemeData(accent: Color(0xFF000000), height: 60);
      const b = GlassNavBarThemeData(accent: Color(0xFFFFFFFF), height: 80);

      expect(GlassNavBarThemeData.lerp(a, b, 0).height, 60);
      expect(GlassNavBarThemeData.lerp(a, b, 1).height, 80);
      expect(GlassNavBarThemeData.lerp(a, b, 0.5).height, 70);
      expect(
        GlassNavBarThemeData.lerp(a, b, 0.5).accent,
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), 0.5),
      );
    });

    test('value equality and hashCode', () {
      const a = GlassNavBarThemeData(accent: Color(0xFF00FF00));
      const b = GlassNavBarThemeData(accent: Color(0xFF00FF00));
      const c = GlassNavBarThemeData(accent: Color(0xFFFF0000));

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('fromColorScheme maps the scheme onto the glass', () {
      final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF0A84FF));
      final theme = GlassNavBarThemeData.fromColorScheme(scheme);

      expect(theme.accent, scheme.primary);
      expect(theme.selection.fill, isNotNull);
      expect(theme.surface.tint.a, lessThan(1));
    });

    test('fromColorScheme picks different tints for light and dark', () {
      final light = GlassNavBarThemeData.fromColorScheme(
        ColorScheme.fromSeed(seedColor: const Color(0xFF0A84FF)),
      );
      final dark = GlassNavBarThemeData.fromColorScheme(
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.dark,
        ),
      );

      expect(light.surface.tint.a, isNot(dark.surface.tint.a));
    });
  });

  group('GlassSurfaceStyle', () {
    test('copyWith and lerp', () {
      const a = GlassSurfaceStyle(blurSigma: 10, borderWidth: 1);
      const b = GlassSurfaceStyle(blurSigma: 30, borderWidth: 3);

      expect(a.copyWith(blurSigma: 20).blurSigma, 20);
      expect(a.copyWith(blurSigma: 20).borderWidth, 1);

      expect(GlassSurfaceStyle.lerp(a, b, 0.5).blurSigma, 20);
      expect(GlassSurfaceStyle.lerp(a, b, 0.5).borderWidth, 2);
      expect(GlassSurfaceStyle.lerp(a, b, 0), a);
      expect(GlassSurfaceStyle.lerp(a, b, 1), b);
    });

    test('the film gradient has a default', () {
      expect(const GlassSurfaceStyle().effectiveFilmGradient, isNotNull);
    });

    test('equality ignores identity but respects shadows', () {
      const a = GlassSurfaceStyle();
      const b = GlassSurfaceStyle();
      const c = GlassSurfaceStyle(shadows: <BoxShadow>[]);

      expect(a, b);
      expect(a, isNot(c));
    });
  });

  group('GlassSelectionStyle', () {
    test('fill defaults to a wash of the accent', () {
      const style = GlassSelectionStyle();
      const accent = Color(0xFF00FF00);

      expect(style.effectiveFill(accent).r, accent.r);
      expect(style.effectiveFill(accent).a, closeTo(0.22, 0.01));
    });

    test('an explicit fill wins over the accent', () {
      const style = GlassSelectionStyle(fill: Color(0xFFFF0000));
      expect(
        style.effectiveFill(const Color(0xFF00FF00)),
        const Color(0xFFFF0000),
      );
    });

    test('the pill radius is a capsule by default', () {
      const style = GlassSelectionStyle();
      expect(style.effectiveBorderRadius(48).topLeft.x, 24);
    });

    test('copyWith and lerp', () {
      const a = GlassSelectionStyle(glowOpacity: 0);
      const b = GlassSelectionStyle(glowOpacity: 1);

      expect(a.copyWith(glowOpacity: 0.5).glowOpacity, 0.5);
      expect(GlassSelectionStyle.lerp(a, b, 0.25).glowOpacity, 0.25);
    });
  });

  group('GlassIconStyle', () {
    test('sizeAt interpolates toward the selected size', () {
      const style = GlassIconStyle(size: 20, selectedSize: 30);
      expect(style.sizeAt(0), 20);
      expect(style.sizeAt(0.5), 25);
      expect(style.sizeAt(1), 30);
    });

    test('sizeAt is constant when no selected size is given', () {
      const style = GlassIconStyle(size: 24);
      expect(style.sizeAt(0), 24);
      expect(style.sizeAt(1), 24);
    });

    test('colorAt crosses from unselected to accent', () {
      const style = GlassIconStyle();
      const accent = Color(0xFFFFFFFF);
      const unselected = Color(0xFF000000);

      expect(style.colorAt(0, accent, unselected), unselected);
      expect(style.colorAt(1, accent, unselected), accent);
    });
  });

  group('GlassMotion', () {
    test('reduced motion collapses every duration to zero', () {
      const motion = GlassMotion();
      final reduced = motion.resolve(disableAnimations: true);

      expect(reduced.selectionDuration, Duration.zero);
      expect(reduced.pressScale, 1);
      expect(motion.resolve(disableAnimations: false), motion);
    });
  });

  group('GlassLabelStyle', () {
    test('behavior predicates', () {
      expect(LabelBehavior.selectedTrailing.isHorizontal, isTrue);
      expect(LabelBehavior.selectedTrailing.revealsOnSelection, isTrue);
      expect(LabelBehavior.alwaysTrailing.revealsOnSelection, isFalse);
      expect(LabelBehavior.alwaysBelow.isHorizontal, isFalse);
      expect(LabelBehavior.iconOnly.showsLabel, isFalse);
    });

    test('text styles default to the accent and the unselected foreground', () {
      const style = GlassLabelStyle();
      expect(
        style.effectiveSelectedTextStyle(const Color(0xFF00FF00)).color,
        const Color(0xFF00FF00),
      );
      expect(
        style.effectiveUnselectedTextStyle(const Color(0xFF808080)).color,
        const Color(0xFF808080),
      );
    });
  });

  group('SelectionTransition', () {
    test('a settled transition reports full progress on one item only', () {
      const transition = SelectionTransition.settled(1);

      expect(transition.progressFor(1), 1);
      expect(transition.progressFor(0), 0);
      expect(transition.isAnimating, isFalse);
    });

    test('mid-flight the outgoing and incoming items sum to one', () {
      const transition = SelectionTransition(
        previousIndex: 0,
        currentIndex: 2,
        t: 0.3,
      );

      expect(transition.progressFor(0), closeTo(0.7, 0.0001));
      expect(transition.progressFor(2), closeTo(0.3, 0.0001));
      expect(transition.progressFor(1), 0);
      expect(transition.isAnimating, isTrue);
    });
  });

  group('GlassBadge', () {
    test('a dot badge carries no count', () {
      const badge = GlassBadge.dot();
      expect(badge.isDot, isTrue);
      expect(badge.displayText, '');
    });

    test('a count badge clamps at maxCount', () {
      expect(const GlassBadge.count(5).displayText, '5');
      expect(const GlassBadge.count(120).displayText, '99+');
      expect(const GlassBadge.count(120, maxCount: 9).displayText, '9+');
    });
  });

  group('GlassNavItem', () {
    test('selectedIcon falls back to icon', () {
      const icon = Icon(Icons.home);
      const selected = Icon(Icons.home_filled);

      const withBoth = GlassNavItem(
        icon: icon,
        selectedIcon: selected,
        label: 'Home',
      );
      const withOne = GlassNavItem(icon: icon, label: 'Home');

      expect(withBoth.iconFor(selected: true), selected);
      expect(withBoth.iconFor(selected: false), icon);
      expect(withOne.iconFor(selected: true), icon);
    });

    test('semanticLabel overrides label', () {
      const item = GlassNavItem(
        icon: Icon(Icons.home),
        label: 'Home',
        semanticLabel: 'Go home',
      );
      expect(item.effectiveSemanticLabel, 'Go home');
      expect(
        const GlassNavItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ).effectiveSemanticLabel,
        'Home',
      );
    });
  });
}
