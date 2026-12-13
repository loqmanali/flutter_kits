import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show immutable;

import 'chart_kit_point.dart';

/// One mark standing on a [ChartKitStop].
@immutable
final class ChartKitMark {
  const ChartKitMark(this.point, {this.color, this.hollow = false});
  final ChartKitPoint point;
  final Color? color;
  final bool hollow;
}

/// Something a finger can select: an x, and the marks of every series that
/// stand there. Touching selects a stop across all series.
@immutable
final class ChartKitStop {
  const ChartKitStop(this.x, this.marks);
  final double x;
  final List<ChartKitMark> marks;
}
