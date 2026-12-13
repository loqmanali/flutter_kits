import 'package:material_ui/material_ui.dart';

import 'calendar_labels.dart';
import 'calendar_localization.dart';
import 'custom_date_picker.dart';
import 'date_picker_type.dart';

/// {@template date_time_range_selector}
/// A tappable, form-field-shaped box that shows what is currently picked.
///
/// Give it one line via [label], or two via [label] + [secondaryLabel] (a
/// range's "from" and "to").
///
/// It used to take a single string and try to split it back apart on `-` and
/// `...` to guess a range out of it — which meant any label holding a dash,
/// an ISO date included, was chopped into a nonsense two-line range.
/// {@endtemplate}
class DateTimeRangeSelector extends StatelessWidget {
  /// {@macro date_time_range_selector}
  const DateTimeRangeSelector({
    required this.label,
    required this.icon,
    this.secondaryLabel,
    this.onTap,
    super.key,
  });

  /// The first (or only) line.
  final String label;

  /// Optional second line — the far end of a range.
  final String? secondaryLabel;

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondaryLabel = this.secondaryLabel;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (secondaryLabel != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      secondaryLabel,
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// {@template date_selector}
/// A [DateTimeRangeSelector] wired to a [CustomDatePicker] dialog: tap it,
/// pick a day, and [onDateSelected] fires once with the result.
///
/// The dialog closes on the pick and reports through its own result, so the
/// callback cannot fire twice for one tap — and the picker opens on the
/// currently selected date rather than always on today.
/// {@endtemplate}
class DateSelector extends StatelessWidget {
  /// {@macro date_selector}
  const DateSelector({
    required this.selectedDate,
    required this.onDateSelected,
    this.label,
    this.icon = Icons.calendar_today,
    this.allowPastDates = true,
    this.allowFutureDates = false,
    this.labels = const CalendarLabels(),
    super.key,
  });

  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  /// Placeholder shown while nothing is selected. Falls back to
  /// [CalendarLabels.today].
  final String? label;

  final IconData icon;
  final bool allowPastDates;
  final bool allowFutureDates;
  final CalendarLabels labels;

  @override
  Widget build(BuildContext context) {
    final selectedDate = this.selectedDate;
    final displayText = selectedDate != null
        ? formatLongDate(context, selectedDate)
        : (label ?? labels.today);

    return DateTimeRangeSelector(
      label: displayText,
      icon: icon,
      onTap: () async {
        final picked = await showDialog<DateTime>(
          context: context,
          builder: (dialogContext) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SingleChildScrollView(
                child: CustomDatePicker(
                  pickerType: DatePickerType.single,
                  labels: labels,
                  allowPastDates: allowPastDates,
                  allowFutureDates: allowFutureDates,
                  initialDate: selectedDate ?? DateTime.now(),
                  onDateSelected: (date) =>
                      Navigator.of(dialogContext).pop(date),
                ),
              ),
            ),
          ),
        );
        if (picked != null) onDateSelected(picked);
      },
    );
  }
}
