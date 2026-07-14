import 'package:flutter/foundation.dart' show immutable;

/// A snapshot of one selection change, in progress.
///
/// A single `0..1` value describes the whole transition. Every animated part of
/// the bar — the indicator's travel, the outgoing label's collapse, the
/// incoming label's reveal, the icon tints — is derived from it, which is why
/// they can never fall out of step.
@immutable
class SelectionTransition {
  /// Creates a transition snapshot.
  const SelectionTransition({
    required this.previousIndex,
    required this.currentIndex,
    required this.t,
  }) : assert(t >= 0 && t <= 1, 't must be within 0..1');

  /// A settled transition on [index], with nothing animating.
  const SelectionTransition.settled(int index)
    : previousIndex = index,
      currentIndex = index,
      t = 1;

  /// The item the selection is leaving.
  final int previousIndex;

  /// The item the selection is entering.
  final int currentIndex;

  /// How far along the transition is, from `0` to `1`.
  final double t;

  /// Whether anything is currently moving.
  bool get isAnimating => t < 1 && previousIndex != currentIndex;

  /// How selected [index] is right now, from `0` to `1`.
  ///
  /// Mid-flight the outgoing item returns `1 - t` and the incoming item returns
  /// `t`, so the two labels cross-fade and the pill's width is continuous.
  double progressFor(int index) {
    if (index == currentIndex && index == previousIndex) return 1;
    if (index == currentIndex) return t;
    if (index == previousIndex) return 1 - t;
    return 0;
  }

  /// The per-item progress for a bar of [itemCount] items.
  List<double> progressList(int itemCount) => <double>[
    for (var i = 0; i < itemCount; i++) progressFor(i),
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectionTransition &&
          other.previousIndex == previousIndex &&
          other.currentIndex == currentIndex &&
          other.t == t;

  @override
  int get hashCode => Object.hash(previousIndex, currentIndex, t);
}
