import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../widgets/dev_log_reveal_switch.dart';
import 'dev_log_option_tile.dart';
import 'dev_log_sheet_frame.dart';

/// What to export: the whole log, or what the list shows now. Pops `false`
/// for the whole log and `true` for the filtered one. Says that credentials
/// are in the file only when the reveal switch is on, and carries the switch.
class DevLogExportSheet extends StatelessWidget {
  const DevLogExportSheet({super.key, required this.shown});

  /// How many entries the list shows now.
  final int shown;

  /// Opens the sheet; null when it is dismissed.
  static Future<bool?> show(BuildContext context, {required int shown}) =>
      showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => DevLogExportSheet(shown: shown),
      );

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    final total = context.devLog.store.length;
    return DevLogSheetFrame(
      title: s.exportTitle,
      children: [
        DevLogOptionTile(
          label: s.exportWhole,
          detail: s.entries(total),
          selected: false,
          onTap: () => Navigator.of(context).pop(false),
        ),
        DevLogOptionTile(
          label: s.exportFiltered,
          detail: s.entries(shown),
          selected: false,
          onTap: () => Navigator.of(context).pop(true),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            look.theme.spaceLg,
            look.theme.spaceSm,
            look.theme.spaceLg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.exportSecretsNote, style: look.meta),
              const DevLogRevealSwitch(),
            ],
          ),
        ),
      ],
    );
  }
}
