import 'package:chart_kit/src/chart_kit_radar_chart.dart';
import 'package:chart_kit/src/chart_kit_radar_data_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _red = Color(0xFFCC0000);
const _blue = Color(0xFF0000CC);

void main() {
  testWidgets('vertexLabelOf: one node per vertex, in order; tap selects it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final selection = ValueNotifier<ChartKitRadarSelection?>(null);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              height: 320,
              child: ChartKitRadarChart(
                titles: const ['A', 'B', 'C', 'D'],
                dataSets: const [
                  ChartKitRadarDataSet(
                    values: [10, 5, 10, 1],
                    color: _red,
                    semanticsLabel: 'Red set',
                  ),
                  ChartKitRadarDataSet(values: [2, 8, 4, 6], color: _blue),
                ],
                selection: selection,
                vertexLabelOf: (d, a) => 'set $d axis $a',
              ),
            ),
          ),
        ),
      ),
    );
    for (var d = 0; d < 2; d++) {
      for (var a = 0; a < 4; a++) {
        expect(find.semantics.byLabel('set $d axis $a'), findsOneWidget);
      }
    }
    expect(find.semantics.byLabel('Red set'), findsNothing);
    tester.semantics.tap(find.semantics.byLabel('set 1 axis 2'));
    await tester.pump();
    expect(selection.value, const ChartKitRadarSelection(1, 2));
    handle.dispose();
  });
}
