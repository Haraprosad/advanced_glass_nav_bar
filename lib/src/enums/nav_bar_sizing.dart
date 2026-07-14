/// How the bar sizes itself inside the constraints it is given.
enum NavBarSizing {
  /// A floating pill that hugs its content, inset from the screen edges.
  floating,

  /// The bar spans the full available width.
  fullWidth,

  /// The bar uses an explicit width supplied by the caller.
  fixedWidth,
}
