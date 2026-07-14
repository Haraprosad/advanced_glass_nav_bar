import 'package:flutter/widgets.dart';

/// The live state of one item, handed to a `GlassNavItemBuilder`.
@immutable
class GlassNavItemState {
  /// Creates an item state snapshot.
  const GlassNavItemState({
    required this.index,
    required this.selected,
    required this.selectionProgress,
    required this.pressed,
  }) : assert(
         selectionProgress >= 0 && selectionProgress <= 1,
         'selectionProgress must be within 0..1',
       );

  /// The item's position in the `items` list.
  final int index;

  /// Whether this item is the current destination.
  final bool selected;

  /// How selected this item is, from `0` (fully unselected) to `1` (fully
  /// selected). Mid-animation both the outgoing and incoming items report a
  /// fractional value, which is what drives the label reveal.
  final double selectionProgress;

  /// Whether the item is currently being pressed.
  final bool pressed;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassNavItemState &&
          other.index == index &&
          other.selected == selected &&
          other.selectionProgress == selectionProgress &&
          other.pressed == pressed;

  @override
  int get hashCode => Object.hash(index, selected, selectionProgress, pressed);
}
