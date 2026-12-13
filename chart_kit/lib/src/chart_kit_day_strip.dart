import 'package:material_ui/material_ui.dart';

/// One button of a [ChartKitDayStrip]: the stops it selects (the last one is
/// chosen on a tap; any of them shows it as selected), a spoken label, and
/// its face, drawn by the caller for the selected or the resting state.
@immutable
final class ChartKitStripButton {
  const ChartKitStripButton({
    required this.stops,
    required this.semanticsLabel,
    required this.label,
  });
  final List<int> stops;
  final String semanticsLabel;
  final Widget Function(BuildContext context, bool selected) label;
}

/// Equal buttons in one row, the x-axis labels and tap targets of the
/// [stage] look. Each is at least [minHeight] tall.
final class ChartKitDayStrip extends StatelessWidget {
  const ChartKitDayStrip({
    required this.buttons,
    required this.selected,
    required this.onSelect,
    required this.fill,
    required this.selectedFill,
    this.gap = 6,
    this.minHeight = 48,
    this.radius = 12,
    super.key,
  });

  final List<ChartKitStripButton> buttons;
  final int? selected;
  final ValueChanged<int> onSelect;
  final Color fill;
  final Color selectedFill;
  final double gap;
  final double minHeight;
  final double radius;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, b) in buttons.indexed) ...[
        if (i > 0) SizedBox(width: gap),
        Expanded(
          child: Semantics(
            button: true,
            selected: b.stops.contains(selected),
            label: b.semanticsLabel,
            excludeSemantics: true,
            onTap: () => onSelect(b.stops.last),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(b.stops.last),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: b.stops.contains(selected) ? selectedFill : fill,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  child: Center(
                    child: b.label(context, b.stops.contains(selected)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
