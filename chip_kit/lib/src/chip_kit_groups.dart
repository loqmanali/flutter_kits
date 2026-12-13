import 'package:material_ui/material_ui.dart';

import 'chip_kit_chip.dart';
import 'chip_kit_metrics.dart';

/// One value chosen out of an open-ended list, as [ChipKitChip]s that wrap.
///
/// [selected] may be null before anything is chosen, or hold a value that is
/// not among [options] while a caller is between two independent filters (a
/// tag already applied, a category not yet chosen) — both draw the same
/// "nothing highlighted" state, because neither is "the option named here".
final class ChipKitChoiceGroup<T extends Object> extends StatelessWidget {
  const ChipKitChoiceGroup({
    required this.metrics,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.chipKey,
    this.chipIcon,
    this.chipBadge,
    this.enabled = true,
    super.key,
  });

  final ChipKitMetrics metrics;

  /// Each value and the label it is read by, in the order they are offered.
  final Map<T, String> options;

  final T? selected;

  final ValueChanged<T> onSelected;

  final Key Function(T value)? chipKey;

  /// A mark drawn before the label, given the value and whether it is chosen.
  final Widget? Function(T value, bool selected)? chipIcon;

  /// A count beside the label, given the value. Null for a chip with no count.
  final ({String count, String semantics})? Function(T value)? chipBadge;

  /// Whether any of them may be tapped. A field that is saving says so once,
  /// at the field, rather than greying every chip in it.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: metrics.gap,
      runSpacing: metrics.gap,
      children: [
        for (final option in options.entries)
          ChipKitChip(
            metrics: metrics,
            chipKey: chipKey?.call(option.key),
            label: option.value,
            icon: chipIcon?.call(option.key, option.key == selected),
            badge: chipBadge?.call(option.key),
            selected: option.key == selected,
            inMutuallyExclusiveGroup: true,
            onTap: enabled ? () => onSelected(option.key) : null,
          ),
      ],
    );
  }
}
