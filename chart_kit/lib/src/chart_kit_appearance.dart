/// The look a chart is drawn in. One switch, not four widgets: every
/// appearance goes through the same layout, axes, touch and tooltip pieces.
///
/// - [classic]: the plain look: the series' own widths and dots.
/// - [hairline]: thin line, a dashed and hollow second series, one hue.
/// - [capsule]: one rounded bar per reading from its low to its high end
///   (draw it with `ChartKitRangeChart`; on a line chart it reads as
///   [hairline]).
/// - [stage]: drawn light on a dark caller-supplied card, with a strip of
///   day buttons under the plot.
enum ChartKitAppearance {
  classic,
  hairline,
  capsule,
  stage;

  /// Whether a floating tooltip card is drawn. Capsule and stage show the
  /// selected reading somewhere else (a header, a readout).
  bool get showsTooltip => this == classic || this == hairline;

  /// Whether the selection stays after the finger lifts.
  bool get holdsSelection => this == capsule || this == stage;
}
