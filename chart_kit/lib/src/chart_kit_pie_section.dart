import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// One section of a pie or donut. The colour is the caller's; [label] is
/// drawn as given (wrapped, never shortened) and [semanticsLabel] is what a
/// screen reader says (falls back to [label]). A zero value is skipped; a
/// negative one throws [ArgumentError] in debug and is skipped in release.
@immutable
final class ChartKitPieSection {
  const ChartKitPieSection({
    required this.value,
    required this.color,
    this.label,
    this.semanticsLabel,
  });

  final double value;
  final Color color;
  final String? label;
  final String? semanticsLabel;

  @override
  bool operator ==(Object other) =>
      other is ChartKitPieSection &&
      other.value == value &&
      other.color == color &&
      other.label == label &&
      other.semanticsLabel == semanticsLabel;

  @override
  int get hashCode => Object.hash(value, color, label, semanticsLabel);
}
