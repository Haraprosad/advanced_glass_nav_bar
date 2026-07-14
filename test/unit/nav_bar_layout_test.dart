import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resolves a bar with simple, round numbers so the expectations below can be
/// asserted exactly rather than approximately.
NavBarMetrics resolve({
  int itemCount = 3,
  NavBarSizing sizing = NavBarSizing.floating,
  Alignment alignment = Alignment.center,
  LabelBehavior behavior = LabelBehavior.selectedTrailing,
  List<double>? labelWidths,
  List<double>? revealFactors,
  int selectedIndex = 0,
  int previousIndex = 0,
  double transition = 1,
  Size available = const Size(400, 100),
  SelectionShape shape = SelectionShape.pill,
  double? fixedWidth,
}) {
  return NavBarLayout.resolve(
    available: available,
    itemCount: itemCount,
    sizing: sizing,
    alignment: alignment,
    behavior: behavior,
    labelWidths: labelWidths ?? List<double>.filled(itemCount, 40),
    revealFactors:
        revealFactors ??
        <double>[
          for (var i = 0; i < itemCount; i++) i == selectedIndex ? 1.0 : 0.0,
        ],
    labelHeight: 16,
    height: 64,
    iconSize: 24,
    labelGap: 8,
    itemSpacing: 0,
    padding: EdgeInsets.zero,
    selectionPadding: EdgeInsets.zero,
    selectionInset: EdgeInsets.zero,
    shape: shape,
    underlineThickness: 3,
    selectedIndex: selectedIndex,
    previousIndex: previousIndex,
    transition: transition,
    fixedWidth: fixedWidth,
  );
}

void main() {
  group('item widths', () {
    test('selectedTrailing grows only the selected item by gap + label', () {
      final metrics = resolve(selectedIndex: 1);

      // Unselected items are the 48pt minimum touch target; the selected one is
      // icon (24) + gap (8) + label (40) = 72.
      expect(metrics.items[0].rect.width, 48);
      expect(metrics.items[1].rect.width, 72);
      expect(metrics.items[2].rect.width, 48);
    });

    test('a half-revealed label yields a half-grown cell', () {
      final metrics = resolve(
        selectedIndex: 1,
        previousIndex: 0,
        transition: 0.5,
        revealFactors: <double>[0.5, 0.5, 0],
      );

      // 24 + (8 + 40) * 0.5 = 48, which is exactly the touch-target floor.
      expect(metrics.items[0].rect.width, 48);
      expect(metrics.items[1].rect.width, 48);
    });

    test('iconOnly never reserves label width', () {
      final metrics = resolve(behavior: LabelBehavior.iconOnly);
      for (final item in metrics.items) {
        expect(item.contentWidth, 24);
      }
    });

    test('alwaysTrailing reserves the label on every item', () {
      final metrics = resolve(behavior: LabelBehavior.alwaysTrailing);
      for (final item in metrics.items) {
        expect(item.contentWidth, 72);
      }
    });

    test('stacked behaviors reserve label width up front, so no reflow', () {
      final selected = resolve(
        behavior: LabelBehavior.selectedBelow,
        selectedIndex: 0,
      );
      final other = resolve(
        behavior: LabelBehavior.selectedBelow,
        selectedIndex: 2,
      );

      // Moving the selection must not change any item's width.
      for (var i = 0; i < 3; i++) {
        expect(selected.items[i].rect, other.items[i].rect);
      }
    });
  });

  group('alignment', () {
    // This is the reference package's bug: it returned a min-width Row into
    // loose constraints and was always left-aligned. Alignment must be honored.
    test('centers the floating bar within the available width', () {
      final metrics = resolve(itemCount: 3, behavior: LabelBehavior.iconOnly);

      // 3 * 48 = 144 wide, centered in 400 => left = 128.
      expect(metrics.barRect.width, 144);
      expect(metrics.barRect.left, 128);
    });

    test('honors left and right alignment', () {
      final left = resolve(
        alignment: Alignment.centerLeft,
        behavior: LabelBehavior.iconOnly,
      );
      final right = resolve(
        alignment: Alignment.centerRight,
        behavior: LabelBehavior.iconOnly,
      );

      expect(left.barRect.left, 0);
      expect(right.barRect.left, 400 - 144);
    });
  });

  group('sizing', () {
    test('fullWidth spans the constraints and spreads the slack evenly', () {
      final metrics = resolve(
        sizing: NavBarSizing.fullWidth,
        behavior: LabelBehavior.iconOnly,
      );

      expect(metrics.barRect.width, 400);
      // 400 - 144 = 256 of slack, split three ways => 48 + 85.33 each.
      for (final item in metrics.items) {
        expect(item.rect.width, closeTo(400 / 3, 0.01));
      }
      expect(metrics.items.last.rect.right, closeTo(400, 0.01));
    });

    test('floating hugs its content', () {
      final metrics = resolve(behavior: LabelBehavior.iconOnly);
      expect(metrics.barRect.width, 144);
    });

    test('fixedWidth uses the width it is given', () {
      final metrics = resolve(
        sizing: NavBarSizing.fixedWidth,
        fixedWidth: 300,
        behavior: LabelBehavior.iconOnly,
      );
      expect(metrics.barRect.width, 300);
    });

    test('floating never overflows the available width', () {
      final metrics = resolve(
        itemCount: 6,
        available: const Size(200, 100),
        behavior: LabelBehavior.iconOnly,
      );
      expect(metrics.barRect.width, 200);
    });
  });

  group('indicator', () {
    test('travels from the previous item to the current one', () {
      final start = resolve(
        previousIndex: 0,
        selectedIndex: 1,
        transition: 0,
        behavior: LabelBehavior.iconOnly,
      );
      final end = resolve(
        previousIndex: 0,
        selectedIndex: 1,
        transition: 1,
        behavior: LabelBehavior.iconOnly,
      );
      final mid = resolve(
        previousIndex: 0,
        selectedIndex: 1,
        transition: 0.5,
        behavior: LabelBehavior.iconOnly,
      );

      expect(start.indicatorRect, start.items[0].rect);
      expect(end.indicatorRect, end.items[1].rect);
      expect(
        mid.indicatorRect.left,
        closeTo((start.items[0].rect.left + end.items[1].rect.left) / 2, 0.01),
      );
    });

    test('circle indicator centres on the icon, not the cell', () {
      final metrics = resolve(selectedIndex: 1, shape: SelectionShape.circle);

      // In a trailing layout the icon sits left of the label, so the circle
      // must follow the icon rather than the widened cell.
      expect(
        metrics.indicatorRect.center.dx,
        closeTo(metrics.items[1].iconCenter.dx, 0.01),
      );
      expect(
        metrics.indicatorRect.center.dx,
        isNot(closeTo(metrics.items[1].rect.center.dx, 0.01)),
      );
    });

    test('underline sits at the bottom of the cell', () {
      final metrics = resolve(shape: SelectionShape.underline);
      expect(metrics.indicatorRect.height, 3);
      expect(metrics.indicatorRect.bottom, metrics.items[0].rect.bottom);
    });
  });

  group('height', () {
    test('grows to fit a stacked label', () {
      final metrics = resolve(behavior: LabelBehavior.alwaysBelow);
      // icon (24) + gap (8) + label (16) = 48, under the 64 theme height.
      expect(metrics.barRect.height, 64);
    });

    test('never shrinks below the content it must hold', () {
      final metrics = NavBarLayout.resolve(
        available: const Size(400, 100),
        itemCount: 2,
        sizing: NavBarSizing.floating,
        alignment: Alignment.center,
        behavior: LabelBehavior.alwaysBelow,
        labelWidths: const <double>[40, 40],
        revealFactors: const <double>[1, 0],
        labelHeight: 40,
        height: 40,
        iconSize: 24,
        labelGap: 8,
        itemSpacing: 0,
        padding: EdgeInsets.zero,
        selectionPadding: EdgeInsets.zero,
        selectionInset: EdgeInsets.zero,
        shape: SelectionShape.pill,
        underlineThickness: 3,
        selectedIndex: 0,
        previousIndex: 0,
        transition: 1,
      );
      // 24 + 8 + 40 = 72 beats the requested height of 40.
      expect(metrics.barRect.height, 72);
    });
  });

  test('every item clears the 48pt minimum touch target', () {
    final metrics = resolve(itemCount: 5, behavior: LabelBehavior.iconOnly);
    for (final item in metrics.items) {
      expect(item.rect.width, greaterThanOrEqualTo(48));
    }
  });
}
