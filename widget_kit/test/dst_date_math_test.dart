import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_kit/src/inputs/dob_picker/dob_picker_sheet.dart';
import 'package:widget_kit/src/slot_time_picker/src/config/slot_date_config.dart';
import 'package:widget_kit/src/slot_time_picker/src/utils/slot_date_math.dart';

/// Calendar days must not depend on the length of a day. These hold in every
/// time zone; to exercise a DST change run them with `TZ=Africa/Cairo` and
/// `TZ=Europe/London`.
void main() {
  test('buildDays returns every day of every month', () {
    const config = SlotDateConfig(direction: DateDirection.all);
    for (var year = 2024; year <= 2027; year++) {
      for (var month = 1; month <= 12; month++) {
        final days = SlotDateMath.buildDays(DateTime(year, month), config);
        expect(
          days.map((d) => d.day),
          List.generate(DateTime.utc(year, month + 1, 0).day, (i) => i + 1),
          reason: '$year-$month',
        );
      }
    }
  });

  testWidgets('the date of birth picker keeps the last day of March', (
    tester,
  ) async {
    DateTime? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await showModalBottomSheet<DateTime>(
                context: context,
                builder: (_) => DobPickerSheet(
                  initialDate: DateTime(2024, 3, 31),
                  firstYear: 2000,
                  lastDate: DateTime(2025, 12, 31),
                  locale: 'en',
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(picked, DateTime(2024, 3, 31));
  });
}
