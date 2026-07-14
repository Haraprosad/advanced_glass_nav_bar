/// Controls when and where an item's label is rendered relative to its icon.
enum LabelBehavior {
  /// Icon above the label; both are always visible (the classic tab bar look).
  alwaysBelow,

  /// Label sits under the icon, but only for the selected item.
  selectedBelow,

  /// Icon with the label to its right; both are always visible.
  alwaysTrailing,

  /// Icon only when unselected; icon with the label to its right when selected.
  ///
  /// The label's width animates from zero to its measured width as the item
  /// becomes selected, and the selection indicator grows in lock-step, so the
  /// pill and the label reveal stay in sync.
  selectedTrailing,

  /// Labels are never rendered; they are still used for semantics and tooltips.
  iconOnly,
}

/// Convenience predicates for [LabelBehavior].
extension LabelBehaviorX on LabelBehavior {
  /// Whether the label is laid out horizontally next to the icon.
  bool get isHorizontal =>
      this == LabelBehavior.alwaysTrailing ||
      this == LabelBehavior.selectedTrailing;

  /// Whether the label is only revealed for the selected item.
  bool get revealsOnSelection =>
      this == LabelBehavior.selectedBelow ||
      this == LabelBehavior.selectedTrailing;

  /// Whether this behavior ever renders a label at all.
  bool get showsLabel => this != LabelBehavior.iconOnly;
}
