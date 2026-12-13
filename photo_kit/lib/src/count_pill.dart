import 'package:material_ui/material_ui.dart';

import 'photo_picker_config.dart';

/// "2/5" beside the section title.
class CountPill extends StatelessWidget {
  const CountPill({
    required this.count,
    required this.max,
    required this.colors,
    super.key,
  });

  final int count;
  final int max;
  final PhotoPickerColors colors;

  @override
  Widget build(BuildContext context) {
    final full = count >= max;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: full ? colors.accent : colors.counter,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        '$count/$max',
        // A count is left-to-right data: "2/5" flips to "5/2" in an Arabic
        // paragraph without this.
        textDirection: TextDirection.ltr,
        style: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: full ? Theme.of(context).colorScheme.onSecondary : colors.hint,
        ),
      ),
    );
  }
}
