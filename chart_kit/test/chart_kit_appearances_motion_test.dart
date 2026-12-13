import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  group('motion', () {
    const motion = ChartKitMotion(
      arrive: Duration(milliseconds: 280),
      quick: Duration(milliseconds: 150),
      grow: Duration(milliseconds: 320),
    );
    final fade = find.byType(TweenAnimationBuilder<double>);

    testWidgets('reduce motion draws the final state with nothing animated', (
      t,
    ) async {
      await t.pumpWidget(
        host(ChartKitLineChart(series: [upper], motion: motion), still: true),
      );
      expect(fade, findsNothing);
      expect(find.byType(ClipRect), findsNothing);
    });

    testWidgets('without reduce motion the entrance fades in and settles', (
      t,
    ) async {
      await t.pumpWidget(
        host(ChartKitLineChart(series: [upper], motion: motion), still: false),
      );
      expect(fade, findsOneWidget);
      await t.pumpAndSettle();
    });

    testWidgets('hairline wipes in over grow and moves no point', (t) async {
      await t.pumpWidget(
        host(
          ChartKitLineChart(
            series: [upper],
            appearance: ChartKitAppearance.hairline,
            motion: motion,
          ),
          still: false,
        ),
      );
      final before = linePainter(t).offsetsFor(0);
      await t.pump(const Duration(milliseconds: 100));
      expect(linePainter(t).offsetsFor(0), before);
      await t.pumpAndSettle();
      expect(linePainter(t).offsetsFor(0), before);
    });
  });

  test('capsule and stage hold a selection; only classic and hairline tip', () {
    expect(ChartKitAppearance.capsule.holdsSelection, isTrue);
    expect(ChartKitAppearance.stage.holdsSelection, isTrue);
    expect(ChartKitAppearance.classic.showsTooltip, isTrue);
    expect(ChartKitAppearance.stage.showsTooltip, isFalse);
    expect(ChartKitAppearance.capsule.showsTooltip, isFalse);
  });

  test('layoutOf support still builds', () {
    expect(layoutOf(const Size(10, 10)).plot.width, 10);
  });
}
