import 'package:chart_kit/chart_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: ExamplePage()));

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  static const _values = [12.0, 18.0, 9.0, 22.0, 16.0, 25.0, 19.0];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final axes = ChartKitAxes(
      yValues: const [0, 10, 20, 30],
      yLabel: (context, v) => Text('${v.round()}'),
      yLabelWidth: 32,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('chart_kit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 220,
            child: ChartKitLineChart(
              appearance: ChartKitAppearance.hairline,
              axes: axes,
              minY: 0,
              maxY: 30,
              series: [
                ChartKitLineSeries(
                  color: scheme.primary,
                  points: [
                    for (var i = 0; i < _values.length; i++)
                      ChartKitPoint(i.toDouble(), _values[i]),
                  ],
                ),
              ],
              tooltipBuilder: (context, stop) => Text('${_values[stop]}'),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: ChartKitBarChart(
              axes: axes,
              minY: 0,
              maxY: 30,
              barWidth: 16,
              bars: [
                for (final v in _values)
                  ChartKitBar(value: v, color: scheme.primary),
              ],
              pointLabel: (i) => 'Bar ${i + 1}: ${_values[i]}',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 240,
            child: ChartKitPieChart(
              holeRadiusFraction: .6,
              sections: [
                ChartKitPieSection(
                  value: 3,
                  color: scheme.primary,
                  label: 'Done',
                ),
                ChartKitPieSection(
                  value: 1,
                  color: scheme.tertiary,
                  label: 'Open',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
