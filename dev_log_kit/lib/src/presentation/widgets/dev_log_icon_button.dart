import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// An icon button with a 48 dp touch area, a tooltip and a spoken label.
class DevLogIconButton extends StatelessWidget {
  const DevLogIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Defaults to the scheme's primary.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      constraints: BoxConstraints(
        minWidth: look.theme.minTap,
        minHeight: look.theme.minTap,
      ),
      icon: Icon(
        icon,
        color: onPressed == null ? null : color ?? look.scheme.primary,
      ),
    );
  }
}
