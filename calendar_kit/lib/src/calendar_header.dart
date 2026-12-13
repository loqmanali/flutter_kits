import 'package:material_ui/material_ui.dart';

import 'calendar_labels.dart';
import 'calendar_localization.dart';

/// {@template calendar_header}
/// The bar above the month grid: the month title between two arrows, and —
/// when [showQuickPicks] is on — a row of "today / tomorrow / next week" chips
/// above it.
/// {@endtemplate}
class CalendarHeader extends StatefulWidget {
  /// {@macro calendar_header}
  const CalendarHeader({
    required this.displayedMonth,
    required this.onPrevious,
    required this.onNext,
    required this.onDateSelected,
    this.labels = const CalendarLabels(),
    this.showQuickPicks = false,
    super.key,
  });

  /// Any date inside the month being shown.
  final DateTime displayedMonth;

  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Fired by a quick-pick chip.
  final ValueChanged<DateTime> onDateSelected;

  final CalendarLabels labels;

  /// Whether to offer the quick-pick chips.
  final bool showQuickPicks;

  @override
  State<CalendarHeader> createState() => _CalendarHeaderState();
}

class _CalendarHeaderState extends State<CalendarHeader> {
  int? _selectedQuickPick;

  /// Days from today for each chip, in the order they are drawn.
  static const _offsets = [0, 1, 7];

  void _handleQuickPick(int index) {
    setState(() => _selectedQuickPick = index);
    widget.onDateSelected(DateTime.now().add(Duration(days: _offsets[index])));
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quickPicks = [labels.today, labels.tomorrow, labels.nextWeek];
    // The Row already flips for RTL, but the glyphs do not: a left-pointing
    // chevron sitting on the right of an Arabic calendar pointed back at the
    // month it was leaving.
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showQuickPicks)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  labels.chooseBestDate,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < quickPicks.length; i++)
                      ChoiceChip(
                        label: Text(quickPicks[i]),
                        selected: _selectedQuickPick == i,
                        onSelected: (_) => _handleQuickPick(i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: labels.previousMonth,
              icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
              onPressed: widget.onPrevious,
              color: colors.onSurfaceVariant,
            ),
            Text(
              formatMonthTitle(context, widget.displayedMonth),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
              ),
            ),
            IconButton(
              tooltip: labels.nextMonth,
              icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
              onPressed: widget.onNext,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ],
    );
  }
}
