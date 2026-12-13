import 'package:chip_kit/chip_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MaterialApp(home: ExamplePage()));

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

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  final _period = ValueNotifier('week');

  @override
  void dispose() {
    _period.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('chip_kit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            ValueListenableBuilder(
              valueListenable: _period,
              builder: (context, period, _) => ChipKitChoiceGroup<String>(
                metrics: _metrics,
                options: const {'week': 'Week', 'month': 'Month'},
                selected: period,
                onSelected: (value) => _period.value = value,
              ),
            ),
            const ChipKitChip(
              metrics: _metrics,
              label: 'Static label',
              selected: false,
              onTap: null,
            ),
          ],
        ),
      ),
    );
  }
}
