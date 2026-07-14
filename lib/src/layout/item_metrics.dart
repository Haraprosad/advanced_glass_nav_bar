import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart' show immutable;

/// The resolved geometry of a single navigation item.
///
/// Produced by `NavBarLayout.resolve` and consumed by both the Flutter
/// fallback and the native iOS path, so the two can never drift apart.
@immutable
class ItemMetrics {
  /// Creates metrics for one item.
  const ItemMetrics({
    required this.index,
    required this.rect,
    required this.contentWidth,
    required this.iconCenter,
    required this.labelRevealFactor,
  });

  /// The item's position in the `items` list.
  final int index;

  /// The item's cell, in the bar's coordinate space. This is the hit target.
  final Rect rect;

  /// The width of the icon (plus the revealed part of the label) inside
  /// [rect]. Always `<= rect.width`; the difference is free space that centres
  /// the content within the cell.
  final double contentWidth;

  /// The centre of the icon, in the bar's coordinate space.
  ///
  /// This is what a circle indicator and a badge anchor to. It is *not* the
  /// centre of [rect] for trailing label behaviors, where the icon sits to the
  /// left of the revealed label.
  final Offset iconCenter;

  /// How much of the label is revealed, from `0` (hidden) to `1` (full width).
  final double labelRevealFactor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemMetrics &&
          other.index == index &&
          other.rect == rect &&
          other.contentWidth == contentWidth &&
          other.iconCenter == iconCenter &&
          other.labelRevealFactor == labelRevealFactor;

  @override
  int get hashCode =>
      Object.hash(index, rect, contentWidth, iconCenter, labelRevealFactor);

  @override
  String toString() =>
      'ItemMetrics(index: $index, rect: $rect, '
      'contentWidth: $contentWidth, iconCenter: $iconCenter, '
      'labelRevealFactor: $labelRevealFactor)';
}

/// The resolved geometry of the whole bar.
@immutable
class NavBarMetrics {
  /// Creates metrics for the bar.
  const NavBarMetrics({
    required this.barRect,
    required this.items,
    required this.indicatorRect,
  });

  /// The glass panel, in the coordinate space of the box the bar was laid out
  /// in. Item rects are relative to this panel's origin.
  final Rect barRect;

  /// Per-item geometry, in `items` order.
  final List<ItemMetrics> items;

  /// The selection indicator's rect, relative to [barRect]'s origin.
  final Rect indicatorRect;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NavBarMetrics &&
          other.barRect == barRect &&
          other.indicatorRect == indicatorRect &&
          _listEquals(other.items, items);

  @override
  int get hashCode =>
      Object.hash(barRect, indicatorRect, Object.hashAll(items));

  @override
  String toString() =>
      'NavBarMetrics(barRect: $barRect, indicatorRect: $indicatorRect, '
      'items: $items)';
}

bool _listEquals(List<ItemMetrics> a, List<ItemMetrics> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
