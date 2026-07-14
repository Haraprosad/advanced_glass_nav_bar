import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter/painting.dart' show Alignment, EdgeInsets;

import '../enums/label_behavior.dart';
import '../enums/nav_bar_sizing.dart';
import '../enums/selection_shape.dart';
import 'item_metrics.dart';

/// The single source of truth for the bar's geometry.
///
/// This is pure math: no widgets, no side effects, no `BuildContext`. The
/// Flutter fallback and the native iOS bar both render from the [NavBarMetrics]
/// this produces, which is what keeps the two paths pixel-aligned.
abstract final class NavBarLayout {
  /// The smallest tappable extent, per the platform accessibility guidelines.
  static const double minTouchTarget = 48;

  /// Resolves the geometry of the whole bar.
  ///
  /// [revealFactors] carries the per-item label reveal (`0..1`) and is what
  /// makes the `selectedTrailing` pill grow: item widths are a function of it,
  /// so the caller can drive the entire layout from one animation value.
  ///
  /// [previousIndex], [selectedIndex] and [transition] position the indicator:
  /// it is interpolated from the item it is leaving to the one it is entering.
  static NavBarMetrics resolve({
    required Size available,
    required int itemCount,
    required NavBarSizing sizing,
    required Alignment alignment,
    required LabelBehavior behavior,
    required List<double> labelWidths,
    required List<double> revealFactors,
    required double labelHeight,
    required double height,
    required double iconSize,
    required double labelGap,
    required double itemSpacing,
    required EdgeInsets padding,
    required EdgeInsets selectionPadding,
    required EdgeInsets selectionInset,
    required SelectionShape shape,
    required double underlineThickness,
    required int selectedIndex,
    required int previousIndex,
    required double transition,
    double? fixedWidth,
  }) {
    assert(itemCount > 0, 'a nav bar needs at least one item');
    assert(
      labelWidths.length == itemCount,
      'labelWidths must have one entry per item',
    );
    assert(
      revealFactors.length == itemCount,
      'revealFactors must have one entry per item',
    );
    assert(
      sizing != NavBarSizing.fixedWidth || fixedWidth != null,
      'NavBarSizing.fixedWidth requires an explicit width',
    );

    // 1. How tall must the bar be to fit its content?
    final stacksLabel =
        behavior == LabelBehavior.alwaysBelow ||
        behavior == LabelBehavior.selectedBelow;
    final contentHeight = stacksLabel
        ? iconSize + labelGap + labelHeight
        : iconSize;
    final barHeight = math.max(
      height,
      contentHeight + padding.vertical + selectionPadding.vertical,
    );

    // 2. How wide is each item's content at its current reveal?
    final contentWidths = <double>[
      for (var i = 0; i < itemCount; i++)
        _contentWidth(
          behavior: behavior,
          iconSize: iconSize,
          labelGap: labelGap,
          labelWidth: labelWidths[i],
          reveal: revealFactors[i],
        ),
    ];
    final cellWidths = <double>[
      for (final content in contentWidths)
        math.max(content + selectionPadding.horizontal, minTouchTarget),
    ];

    // 3. How wide is the bar?
    final intrinsicWidth =
        cellWidths.reduce((a, b) => a + b) +
        itemSpacing * (itemCount - 1) +
        padding.horizontal;
    final barWidth = switch (sizing) {
      NavBarSizing.fullWidth => available.width,
      NavBarSizing.fixedWidth => fixedWidth!,
      NavBarSizing.floating => math.min(intrinsicWidth, available.width),
    };

    // 4. Place the bar inside the available box.
    final barLeft = (available.width - barWidth) * _fraction(alignment.x);
    final barTop = (available.height - barHeight) * _fraction(alignment.y);
    final barRect = Rect.fromLTWH(barLeft, barTop, barWidth, barHeight);

    // 5. Distribute any slack. fullWidth spreads it across every cell so the
    //    items breathe; the other modes keep the group packed and align it.
    final innerWidth = barWidth - padding.horizontal;
    final packedWidth =
        cellWidths.reduce((a, b) => a + b) + itemSpacing * (itemCount - 1);
    final slack = innerWidth - packedWidth;

    final grow = sizing == NavBarSizing.fullWidth && slack > 0
        ? slack / itemCount
        : 0.0;
    final leadOffset = sizing == NavBarSizing.fullWidth
        ? 0.0
        : math.max(0.0, slack) * _fraction(alignment.x);

    // 6. Lay the items out along the row.
    final itemTop = padding.top;
    final itemHeight = barHeight - padding.vertical;
    final items = <ItemMetrics>[];
    var cursor = padding.left + leadOffset;

    for (var i = 0; i < itemCount; i++) {
      final cellWidth = cellWidths[i] + grow;
      final rect = Rect.fromLTWH(cursor, itemTop, cellWidth, itemHeight);
      final contentLeft = rect.left + (cellWidth - contentWidths[i]) / 2;
      final iconCenter = Offset(
        behavior.isHorizontal ? contentLeft + iconSize / 2 : rect.center.dx,
        stacksLabel
            ? itemTop + selectionPadding.top + iconSize / 2
            : rect.center.dy,
      );

      items.add(
        ItemMetrics(
          index: i,
          rect: rect,
          contentWidth: contentWidths[i],
          iconCenter: iconCenter,
          labelRevealFactor: revealFactors[i],
        ),
      );
      cursor += cellWidth + itemSpacing;
    }

    // 7. Fly the indicator from the item it is leaving to the one it enters.
    final from = _indicatorFor(
      items[previousIndex.clamp(0, itemCount - 1)],
      shape: shape,
      inset: selectionInset,
      underlineThickness: underlineThickness,
    );
    final to = _indicatorFor(
      items[selectedIndex.clamp(0, itemCount - 1)],
      shape: shape,
      inset: selectionInset,
      underlineThickness: underlineThickness,
    );

    return NavBarMetrics(
      barRect: barRect,
      items: items,
      indicatorRect: Rect.lerp(from, to, transition.clamp(0, 1))!,
    );
  }

  /// The width of one item's content at the given label [reveal].
  ///
  /// Only the trailing behaviors animate their width. The stacked behaviors
  /// reserve the label's full width up front and reveal it vertically, so
  /// neighbouring items never reflow.
  static double _contentWidth({
    required LabelBehavior behavior,
    required double iconSize,
    required double labelGap,
    required double labelWidth,
    required double reveal,
  }) {
    return switch (behavior) {
      LabelBehavior.iconOnly => iconSize,
      LabelBehavior.alwaysTrailing => iconSize + labelGap + labelWidth,
      LabelBehavior.selectedTrailing =>
        iconSize + (labelGap + labelWidth) * reveal.clamp(0, 1),
      LabelBehavior.alwaysBelow ||
      LabelBehavior.selectedBelow => math.max(iconSize, labelWidth),
    };
  }

  static Rect _indicatorFor(
    ItemMetrics item, {
    required SelectionShape shape,
    required EdgeInsets inset,
    required double underlineThickness,
  }) {
    return switch (shape) {
      SelectionShape.circle => Rect.fromCircle(
        center: item.iconCenter,
        radius: math.max(item.rect.height - inset.vertical, 0) / 2,
      ),
      SelectionShape.underline => Rect.fromLTWH(
        item.rect.left + inset.left,
        item.rect.bottom - underlineThickness,
        math.max(item.rect.width - inset.horizontal, 0),
        underlineThickness,
      ),
      SelectionShape.pill ||
      SelectionShape.custom ||
      SelectionShape.none => inset.deflateRect(item.rect),
    };
  }

  /// Maps an [Alignment] axis value (`-1..1`) onto a `0..1` fraction.
  static double _fraction(double alignmentValue) =>
      ((alignmentValue + 1) / 2).clamp(0.0, 1.0);
}
