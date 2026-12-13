import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Offset;

/// What caused a selection event.
enum ChartKitTouchKind {
  /// A finger or pointer landed on the plot.
  down,

  /// It moved (dragged) to another stop.
  move,

  /// It lifted.
  up,

  /// The gesture was taken over (a scroll) or cancelled.
  cancel,

  /// A mouse moved over the plot.
  hover,

  /// The mouse left the plot.
  hoverExit,

  /// A long press landed on a stop.
  longPress,

  /// A screen reader activated a point's node.
  semantics,

  /// The selection was set from code (a [ChartKitSelectionController], the
  /// day strip).
  programmatic,
}

/// One selection event. [index] is the stop; null when the event clears it
/// (`up`, `cancel`, `hoverExit`) or when a controller was cleared.
/// [localPosition] is in the plot's own coordinates, null when no pointer
/// was involved. [itemIndex] is the rod of a bar group the pointer is over
/// (null for a chart without groups, or when no pointer was involved).
@immutable
final class ChartKitTouch {
  const ChartKitTouch({
    required this.index,
    required this.kind,
    this.localPosition,
    this.itemIndex,
  });

  final int? index;
  final int? itemIndex;
  final ChartKitTouchKind kind;
  final Offset? localPosition;
}

/// Holds the selected stop of a chart from outside it: set [value] to show
/// the marker and tooltip at that stop, null to clear. Pass the same
/// controller to a chart and its selection lives in it: a controller owns
/// persistence, so lifting the finger or the mouse leaving no longer clears
/// it. On the looks that hold their selection, null reads as the last stop.
final class ChartKitSelectionController extends ValueNotifier<int?> {
  ChartKitSelectionController([super.value]);

  void clear() => value = null;
}
