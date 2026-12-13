import 'package:material_ui/material_ui.dart';

import 'calendar_localization.dart';

/// {@template day_button}
/// One cell of the month grid.
///
/// Draws the day number over the selection chrome: a filled square for the
/// single selection, filled ends and a tinted band for a range. Days from the
/// neighbouring months are dimmed rather than drawn as if they belonged to the
/// month on screen.
/// {@endtemplate}
class DayButton extends StatelessWidget {
  /// {@macro day_button}
  const DayButton({
    required this.date,
    required this.isCurrentMonth,
    this.isSelected = false,
    this.isInRange = false,
    this.isRangeStart = false,
    this.isRangeEnd = false,
    this.onPressed,
    super.key,
  });

  /// The day this cell stands for.
  final DateTime date;

  /// False for the leading/trailing days borrowed from the adjacent months.
  /// They stay tappable, but are drawn dimmed — otherwise the 31st of last
  /// month is indistinguishable from a day of the month being shown.
  final bool isCurrentMonth;

  final bool isSelected;
  final bool isInRange;
  final bool isRangeStart;
  final bool isRangeEnd;

  /// Null disables the cell (an unselectable past or future date).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isSelectable = onPressed != null;
    final isRangeEdge = isRangeStart || isRangeEnd;

    return Semantics(
      // Without a label a screen reader announces a bare number with no month
      // and no hint that it is the current selection.
      label: formatFullDate(context, date),
      selected: isSelected || isRangeEdge,
      child: MergeSemantics(
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _backgroundColor(colors, isSelectable),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Stack(
            children: [
              if (isInRange || isRangeEdge)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isRangeEdge
                          ? colors.primary.withValues(alpha: 0.9)
                          : colors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border(
                        left: isRangeStart
                            ? BorderSide.none
                            : BorderSide(
                                color: colors.primary.withValues(alpha: 0.1),
                              ),
                        right: isRangeEnd
                            ? BorderSide.none
                            : BorderSide(
                                color: colors.primary.withValues(alpha: 0.1),
                              ),
                      ),
                    ),
                  ),
                ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: BorderSide(color: _borderColor(colors, isSelectable)),
                  ),
                ),
                onPressed: onPressed,
                child: Center(
                  child: Text(
                    '${date.day}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _textColor(colors, isSelectable),
                      fontWeight: isSelected || isRangeEdge
                          ? FontWeight.w600
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _backgroundColor(ColorScheme colors, bool isSelectable) {
    if (!isSelectable) return colors.surfaceContainerHighest;
    if (isSelected) return colors.primary;
    return colors.surface;
  }

  Color _borderColor(ColorScheme colors, bool isSelectable) {
    if (isSelected) return colors.primary;
    return colors.outline;
  }

  Color _textColor(ColorScheme colors, bool isSelectable) {
    if (!isSelectable) return colors.onSurfaceVariant;
    if (isSelected || isRangeStart || isRangeEnd) return colors.onPrimary;
    if (isInRange) return colors.primary;
    // A borrowed day from the month either side reads as filler, not as a day
    // of the month on screen.
    if (!isCurrentMonth) {
      return colors.onSurfaceVariant.withValues(alpha: 0.5);
    }
    return colors.onSurface;
  }
}
