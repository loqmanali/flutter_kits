import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware names, read from `intl` rather than injected string by string.
///
/// The calendar used to take seven weekday captions from the host and then
/// format its own title with a bare `DateFormat('MMMM yyyy')` — which ignores
/// the locale entirely, so an Arabic app got Arabic weekdays above an English
/// month name.
///
/// [DateFormat] throws on a locale it has no symbols for (a host without
/// `flutter_localizations` loaded), so every lookup here falls back to the
/// default locale rather than taking the widget tree down with it.
String? _safeLocale(BuildContext context) {
  final locale = Localizations.maybeLocaleOf(context)?.toString();
  if (locale == null) return null;
  return DateFormat.localeExists(locale) ? locale : null;
}

/// "September 2026" in the ambient locale.
String formatMonthTitle(BuildContext context, DateTime month) =>
    DateFormat.yMMMM(_safeLocale(context)).format(month);

/// "September 1, 2026" in the ambient locale — used for semantics.
String formatFullDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMMd(_safeLocale(context)).format(date);

/// "Tuesday, September 1, 2026" in the ambient locale.
String formatLongDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMMEEEEd(_safeLocale(context)).format(date);

/// The seven short weekday names, Sunday first, in the ambient locale.
///
/// 2024-01-07 is a Sunday; the seven days from it name every weekday exactly
/// once, in the order the grid lays them out.
List<String> shortWeekdayNames(BuildContext context) {
  final format = DateFormat.E(_safeLocale(context));
  return List<String>.generate(
    7,
    (i) => format.format(DateTime(2024, 1, 7 + i)),
    growable: false,
  );
}
