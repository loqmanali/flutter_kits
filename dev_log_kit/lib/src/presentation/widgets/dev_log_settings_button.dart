import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../pages/dev_log_settings_page.dart';
import 'dev_log_icon_button.dart';

/// Opens the log's settings.
class DevLogSettingsButton extends StatelessWidget {
  const DevLogSettingsButton({super.key});

  @override
  Widget build(BuildContext context) => DevLogIconButton(
    key: const ValueKey('dev-log-settings'),
    icon: Icons.tune_rounded,
    label: context.devStrings.settingsTitle,
    onPressed: () => unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const DevLogSettingsPage()),
      ),
    ),
  );
}
