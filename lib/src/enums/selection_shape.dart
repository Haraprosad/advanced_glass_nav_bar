/// The shape drawn behind (or under) the selected item.
enum SelectionShape {
  /// A rounded capsule that wraps the icon and, where applicable, the label.
  pill,

  /// A circle centred on the icon. Labels are not wrapped by the indicator.
  circle,

  /// A short bar under the item.
  underline,

  /// No built-in shape; supply your own via
  /// `GlassSelectionStyle.customBuilder`.
  custom,

  /// Draw nothing at all.
  none,
}
