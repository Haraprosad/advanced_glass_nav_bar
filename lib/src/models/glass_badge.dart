import 'package:flutter/widgets.dart';

/// A badge rendered at the top-trailing corner of a navigation item.
///
/// Three flavours are supported:
///
/// * [GlassBadge.dot] — a small filled circle, for "something is new".
/// * [GlassBadge.count] — a numeric pill, clamped by [maxCount].
/// * [GlassBadge.custom] — any widget you like.
@immutable
class GlassBadge {
  /// Creates a badge. Prefer the named constructors.
  const GlassBadge({
    this.count,
    this.color,
    this.textColor,
    this.custom,
    this.maxCount = 99,
  }) : assert(maxCount > 0, 'maxCount must be positive');

  /// A badge showing [count]. Values above [maxCount] render as `99+`.
  const GlassBadge.count(
    int this.count, {
    this.color,
    this.textColor,
    this.maxCount = 99,
  }) : custom = null,
       assert(count >= 0, 'count cannot be negative'),
       assert(maxCount > 0, 'maxCount must be positive');

  /// A small dot with no number.
  const GlassBadge.dot({this.color})
    : count = null,
      textColor = null,
      custom = null,
      maxCount = 99;

  /// A badge rendered entirely by [custom].
  const GlassBadge.custom(Widget this.custom)
    : count = null,
      color = null,
      textColor = null,
      maxCount = 99;

  /// The number to display, or `null` for a dot badge.
  final int? count;

  /// Background colour. Defaults to the theme's error colour.
  final Color? color;

  /// Colour of the count text. Defaults to white.
  final Color? textColor;

  /// A fully custom badge widget, which replaces all built-in rendering.
  final Widget? custom;

  /// Counts above this value render as `$maxCount+`.
  final int maxCount;

  /// Whether this badge renders as a dot rather than a number.
  bool get isDot => custom == null && count == null;

  /// The text shown for a count badge, e.g. `'99+'`.
  String get displayText {
    final value = count;
    if (value == null) return '';
    return value > maxCount ? '$maxCount+' : '$value';
  }

  /// Returns a copy of this badge with the given fields replaced.
  GlassBadge copyWith({
    int? count,
    Color? color,
    Color? textColor,
    Widget? custom,
    int? maxCount,
  }) {
    return GlassBadge(
      count: count ?? this.count,
      color: color ?? this.color,
      textColor: textColor ?? this.textColor,
      custom: custom ?? this.custom,
      maxCount: maxCount ?? this.maxCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GlassBadge &&
          other.count == count &&
          other.color == color &&
          other.textColor == textColor &&
          other.custom == custom &&
          other.maxCount == maxCount;

  @override
  int get hashCode => Object.hash(count, color, textColor, custom, maxCount);
}
