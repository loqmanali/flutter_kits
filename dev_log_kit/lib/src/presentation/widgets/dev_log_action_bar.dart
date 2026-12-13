import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_button.dart';

/// Pinned under the list: Clear (destructive, asks first) and Copy all.
class DevLogActionBar extends StatelessWidget {
  const DevLogActionBar({
    super.key,
    required this.onClear,
    required this.onCopyAll,
  });

  final VoidCallback? onClear;
  final VoidCallback? onCopyAll;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    return Material(
      color: look.scheme.surfaceContainer,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(look.theme.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DevLogButton(
                  label: s.clear,
                  icon: Icons.delete_outline_rounded,
                  destructive: true,
                  onPressed: onClear,
                ),
              ),
              SizedBox(width: look.theme.spaceMd),
              Expanded(
                child: DevLogButton(
                  label: s.copyAll,
                  icon: Icons.copy_all_rounded,
                  filled: true,
                  onPressed: onCopyAll,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
