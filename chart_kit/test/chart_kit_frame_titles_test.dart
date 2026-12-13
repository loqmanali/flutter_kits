import 'package:chart_kit/chart_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support_frame.dart';

void main() {
  group('axis titles', () {
    for (final w in [360.0, 390.0, 412.0]) {
      for (final scale in [1.0, 1.6]) {
        testWidgets(
          'reserve room and are not cut at ${w.toInt()} dp (x$scale)',
          (t) async {
            const long = 'Upper and lower temperature over the last month';
            await t.pumpWidget(
              frameHost(
                width: w,
                scale: scale,
                frameChart(
                  frameAxes(
                    titles: const ChartKitAxisTitles(
                      yStart: ChartKitAxisTitle(text: 'Distance (km)'),
                      x: ChartKitAxisTitle(text: long),
                      top: ChartKitAxisTitle(text: 'Month'),
                    ),
                  ),
                ),
              ),
            );
            final layer = t.widget<ChartKitAxisTitlesLayer>(
              find.byType(ChartKitAxisTitlesLayer),
            );
            final plot = layer.layout.plot;
            final inset = layer.layout.titleInsets;
            expect(inset.bottom, greaterThan(0));
            expect(inset.top, greaterThan(0));
            expect(inset.left, greaterThan(0));
            expect(plot.bottom, 208 - 24 - inset.bottom);
            expect(plot.top, inset.top);
            expect(plot.left, 40 + inset.left);
            final chart = Rect.fromLTRB(0, 0, w, 208);
            for (final text in [long, 'Month']) {
              final r = t.getRect(find.text(text));
              expect(
                chart.inflate(.01).expandToInclude(r),
                chart.inflate(.01),
                reason: '$text $r',
              );
            }
            // The turned y title: its box, unturned, is as long as the plot is
            // tall and as thick as the room reserved at the side.
            final turned = t.getSize(find.text('Distance (km)'));
            expect(turned.height, lessThanOrEqualTo(inset.left + .01));
            expect(turned.width, lessThanOrEqualTo(208 + .01));
            // The x title sits under the bottom labels, not over them.
            expect(
              t.getRect(find.text(long)).top,
              greaterThanOrEqualTo(plot.bottom + 24 - .01),
            );
            expect(t.getRect(find.text('d1')).top, closeTo(plot.bottom, .01));
            // The wrapped text fits the room reserved for it.
            expect(
              t.getSize(find.text(long)).height,
              lessThanOrEqualTo(inset.bottom + .01),
            );
            if (scale > 1) {
              expect(inset.bottom, greaterThan(20 * scale)); // it wrapped
            }
          },
        );
      }
    }

    testWidgets('yStart is the physical right under RTL', (t) async {
      await t.pumpWidget(
        frameHost(
          dir: TextDirection.rtl,
          frameChart(
            const ChartKitAxes(
              yLabelWidth: 40,
              titles: ChartKitAxisTitles(
                yStart: ChartKitAxisTitle(text: 'Pressure'),
              ),
            ),
          ),
        ),
      );
      final layer = t.widget<ChartKitAxisTitlesLayer>(
        find.byType(ChartKitAxisTitlesLayer),
      );
      expect(layer.layout.titleInsets.right, greaterThan(0));
      expect(layer.layout.titleInsets.left, 0);
      expect(t.getRect(find.text('Pressure')).left, greaterThan(300));
    });
  });

  testWidgets('a chart with none of the new parameters builds no new layers', (
    t,
  ) async {
    await t.pumpWidget(frameHost(frameChart(frameAxes())));
    expect(find.byType(ChartKitAnnotationLabels), findsNothing);
    expect(find.byType(ChartKitAxisTitlesLayer), findsNothing);
  });
}
