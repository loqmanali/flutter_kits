import 'package:material_ui/material_ui.dart';

import 'dev_log_option_tile.dart';
import 'dev_log_sheet_frame.dart';

/// One choice out of a few, with a check on the current one.
abstract final class DevLogChoiceSheet {
  /// Pops the chosen value; null when dismissed.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required Map<T, String> options,
    required T current,
    Map<T, Widget> leading = const {},
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => DevLogSheetFrame(
      title: title,
      children: [
        for (final option in options.entries)
          DevLogOptionTile(
            label: option.value,
            leading: leading[option.key],
            selected: option.key == current,
            onTap: () => Navigator.of(sheet).pop(option.key),
          ),
      ],
    ),
  );
}
