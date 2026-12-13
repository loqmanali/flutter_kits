import 'package:chip_kit/chip_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _metrics = ChipKitMetrics(
  radius: 999,
  horizontalPadding: 16,
  verticalPadding: 8,
  gap: 8,
  restFillOpacity: 1,
  restOutlineOpacity: .5,
  fillDuration: Duration(milliseconds: 150),
  iconGap: 6,
  badgeRadius: 999,
  badgeInsetHorizontal: 6,
  badgeInsetVertical: 1,
  contentHeight: 32,
);

Future<void> _pump(WidgetTester t, Widget child) => t.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  Widget group({ValueChanged<String>? onSelected, bool enabled = true}) =>
      ChipKitChoiceGroup<String>(
        metrics: _metrics,
        options: const {'week': 'Week', 'month': 'Month'},
        selected: 'week',
        enabled: enabled,
        onSelected: onSelected ?? (_) {},
      );

  testWidgets('a group reports the tapped value and marks the chosen one', (
    t,
  ) async {
    final picked = <String>[];
    await _pump(t, group(onSelected: picked.add));
    expect(
      t.getSemantics(find.text('Week')),
      isSemantics(
        isSelected: true,
        isButton: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    expect(t.getSemantics(find.text('Month')), isSemantics(isSelected: false));

    await t.tap(find.text('Month'));
    expect(picked, ['month']);
  });

  testWidgets('a disabled group ignores taps', (t) async {
    final picked = <String>[];
    await _pump(t, group(onSelected: picked.add, enabled: false));
    await t.tap(find.text('Month'));
    expect(picked, isEmpty);
  });

  testWidgets('the height floor applies to tappable chips only', (t) async {
    ChipKitChip chip(VoidCallback? onTap) => ChipKitChip(
      metrics: _metrics,
      label: 'A',
      selected: false,
      onTap: onTap,
    );
    await _pump(t, chip(() {}));
    expect(
      t.getSize(find.byType(ChipKitChip)).height,
      greaterThanOrEqualTo(48),
    );
    await _pump(t, chip(null));
    expect(t.getSize(find.byType(ChipKitChip)).height, lessThan(48));
  });

  testWidgets('remove has its own tap, apart from the chip', (t) async {
    var taps = 0, removes = 0;
    await _pump(
      t,
      ChipKitChip(
        metrics: _metrics,
        label: 'Tag',
        selected: true,
        onTap: () => taps++,
        onRemove: () => removes++,
        removeSemanticsLabel: 'Remove Tag',
      ),
    );
    await t.tap(find.byIcon(Icons.close));
    expect((taps, removes), (0, 1));
  });

  testWidgets('a badged chip is read as one sentence and still tappable', (
    t,
  ) async {
    var taps = 0;
    await _pump(
      t,
      ChipKitChip(
        metrics: _metrics,
        label: 'Inbox',
        badge: (count: '3', semantics: '3 unread'),
        selected: false,
        onTap: () => taps++,
      ),
    );
    expect(find.text('3'), findsOneWidget);
    t.semantics.tap(find.semantics.byLabel('Inbox. 3 unread'));
    expect(taps, 1);
  });
}
