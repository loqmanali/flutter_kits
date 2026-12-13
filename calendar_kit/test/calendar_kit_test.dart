import 'package:calendar_kit/calendar_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDateUtils', () {
    test('leading days fill a Sunday-first first row', () {
      // 2026-09-01 is a Tuesday: Sunday and Monday come from August.
      expect(CalendarDateUtils.getPreviousMonthDays(DateTime(2026, 9)), 2);
      // 2026-02-01 is a Sunday: nothing to borrow.
      expect(CalendarDateUtils.getPreviousMonthDays(DateTime(2026, 2)), 0);
      // 2026-08-01 is a Saturday: the whole first row but one.
      expect(CalendarDateUtils.getPreviousMonthDays(DateTime(2026, 8)), 6);
    });

    test('counts days in a month, leap February included', () {
      expect(CalendarDateUtils.getDaysInMonth(DateTime(2026, 2)), 28);
      expect(CalendarDateUtils.getDaysInMonth(DateTime(2024, 2)), 29);
      expect(CalendarDateUtils.getDaysInMonth(DateTime(2026, 12)), 31);
    });

    test('isSameDay ignores the time of day and nulls', () {
      expect(
        CalendarDateUtils.isSameDay(
          DateTime(2026, 9, 1, 23, 59),
          DateTime(2026, 9, 1),
        ),
        isTrue,
      );
      expect(
        CalendarDateUtils.isSameDay(
          DateTime(2026, 9, 1),
          DateTime(2026, 10, 1),
        ),
        isFalse,
      );
      expect(CalendarDateUtils.isSameDay(null, DateTime(2026, 9, 1)), isFalse);
    });

    test('selectability is judged against the supplied today', () {
      final today = DateTime(2026, 9, 1);
      bool selectable(DateTime d, {bool past = false, bool future = false}) =>
          CalendarDateUtils.isDateSelectable(
            d,
            allowPastDates: past,
            allowFutureDates: future,
            today: today,
          );

      expect(selectable(today), isTrue, reason: 'today is always selectable');
      expect(selectable(DateTime(2026, 8, 31)), isFalse);
      expect(selectable(DateTime(2026, 8, 31), past: true), isTrue);
      expect(selectable(DateTime(2026, 9, 2)), isFalse);
      expect(selectable(DateTime(2026, 9, 2), future: true), isTrue);
      // A time of day must not tip today over into "the future".
      expect(selectable(DateTime(2026, 9, 1, 18, 30)), isTrue);
    });
  });

  group('DateSelectionState', () {
    final state = DateSelectionState(
      pickerType: DatePickerType.range,
      rangeStart: DateTime(2026, 9, 5, 10),
      rangeEnd: DateTime(2026, 9, 9, 17),
    );

    test('range ends match by day even when they carry a time', () {
      expect(state.isRangeStart(DateTime(2026, 9, 5)), isTrue);
      expect(state.isRangeEnd(DateTime(2026, 9, 9)), isTrue);
    });

    test('in-range covers the days between, and only those', () {
      expect(state.isInRange(DateTime(2026, 9, 7)), isTrue);
      expect(state.isInRange(DateTime(2026, 9, 5)), isFalse);
      expect(state.isInRange(DateTime(2026, 9, 9)), isFalse);
      expect(state.isInRange(DateTime(2026, 9, 10)), isFalse);
    });

    test('the 5th of another month is not the range start', () {
      // The old check compared `rangeStart?.day == date.day`, so every 5th on
      // screen — August's, October's — lit up as the start of the range.
      expect(state.isRangeStart(DateTime(2026, 8, 5)), isFalse);
      expect(state.isRangeEnd(DateTime(2026, 10, 9)), isFalse);
    });

    test('a single selection never reports in range mode', () {
      final single = DateSelectionState(selectedDate: DateTime(2026, 9, 5, 8));
      expect(single.isSelected(DateTime(2026, 9, 5)), isTrue);
      expect(single.isSelected(DateTime(2026, 8, 5)), isFalse);
      expect(state.isSelected(DateTime(2026, 9, 5)), isFalse);
    });

    test('startingRange drops the previous end', () {
      // copyWith cannot: passing null keeps the old value, which left a stale
      // end behind and made a second range impossible to pick.
      expect(state.copyWith(rangeEnd: null).rangeEnd, isNotNull);
      final restarted = state.startingRange(DateTime(2026, 9, 20));
      expect(restarted.rangeStart, DateTime(2026, 9, 20));
      expect(restarted.rangeEnd, isNull);
    });
  });

  group('CalendarView', () {
    test('steps across the year boundary in both directions', () {
      expect(CalendarView(2026, 12).next, CalendarView(2027, 1));
      expect(CalendarView(2026, 1).previous, CalendarView(2025, 12));
      expect(CalendarView(2026, 6).nextYear, CalendarView(2027, 6));
    });

    test('rejects an impossible month', () {
      expect(() => CalendarView(2026, 13), throwsA(isA<AssertionError>()));
    });
  });

  group('CustomDatePicker', () {
    Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('opens on the month of the initial date, not on today', (
      tester,
    ) async {
      final initial = DateTime(2030, 3, 14);
      await tester.pumpWidget(
        host(
          CustomDatePicker(
            initialDate: initial,
            allowPastDates: true,
            allowFutureDates: true,
          ),
        ),
      );
      expect(find.text('March 2030'), findsOneWidget);
    });

    testWidgets('a second range can be picked after the first completes', (
      tester,
    ) async {
      final ranges = <DateTimeRange>[];
      await tester.pumpWidget(
        host(
          CustomDatePicker(
            pickerType: DatePickerType.range,
            initialDate: DateTime(2030, 3, 1),
            allowPastDates: true,
            allowFutureDates: true,
            onDateRangeSelected: ranges.add,
          ),
        ),
      );

      Future<void> tapDay(String day) async {
        await tester.tap(find.widgetWithText(DayButton, day).first);
        await tester.pumpAndSettle();
      }

      await tapDay('3');
      await tapDay('6');
      expect(ranges, hasLength(1));
      expect(ranges.single.start.day, 3);
      expect(ranges.single.end.day, 6);

      // The third tap starts over; the fourth must complete a new range.
      await tapDay('10');
      await tapDay('12');
      expect(ranges, hasLength(2));
      expect(ranges.last.start.day, 10);
      expect(ranges.last.end.day, 12);
    });

    testWidgets('a range picked backwards is stored in order', (tester) async {
      final ranges = <DateTimeRange>[];
      await tester.pumpWidget(
        host(
          CustomDatePicker(
            pickerType: DatePickerType.range,
            initialDate: DateTime(2030, 3, 1),
            allowPastDates: true,
            allowFutureDates: true,
            onDateRangeSelected: ranges.add,
          ),
        ),
      );

      await tester.tap(find.widgetWithText(DayButton, '20').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DayButton, '11').first);
      await tester.pumpAndSettle();

      expect(ranges.single.start.day, 11);
      expect(ranges.single.end.day, 20);
    });

    testWidgets('an unselectable day reports nothing', (tester) async {
      final picked = <DateTime>[];
      await tester.pumpWidget(
        host(
          CustomDatePicker(
            initialDate: DateTime.now(),
            allowPastDates: false,
            allowFutureDates: false,
            onDateSelected: picked.add,
          ),
        ),
      );

      final today = DateTime.now().day;
      final other = today == 1 ? '2' : '1';
      await tester.tap(find.widgetWithText(DayButton, other).first);
      await tester.pumpAndSettle();
      expect(picked, isEmpty);

      await tester.tap(find.widgetWithText(DayButton, '$today').first);
      await tester.pumpAndSettle();
      expect(picked, hasLength(1));
    });
  });

  group('DateSelector', () {
    testWidgets('reports one date and closes the dialog', (tester) async {
      final picked = <DateTime>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateSelector(
              selectedDate: DateTime(2030, 3, 10),
              allowPastDates: true,
              allowFutureDates: true,
              onDateSelected: picked.add,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DateTimeRangeSelector));
      await tester.pumpAndSettle();
      expect(find.text('March 2030'), findsOneWidget);

      await tester.tap(find.widgetWithText(DayButton, '18').first);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing, reason: 'the dialog closes');
      expect(picked, hasLength(1), reason: 'and reports exactly once');
      expect(picked.single.day, 18);
    });
  });
}
