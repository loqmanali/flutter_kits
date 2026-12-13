import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A button at least `minTap` high whose label wraps. [destructive] is the
/// error colour; [filled] is the solid one, otherwise it is outlined.
class DevLogButton extends StatelessWidget {
  const DevLogButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final scheme = look.scheme;
    final accent = !destructive
        ? scheme.primary
        : filled
        ? look.dangerBand
        : scheme.error;
    final onAccent = destructive ? look.bandInk : scheme.onPrimary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(look.theme.radiusMd),
      side: filled ? BorderSide.none : BorderSide(color: accent),
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: filled ? onAccent : accent),
          SizedBox(width: look.theme.spaceSm),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: look.label.copyWith(
              color: filled ? onAccent : accent,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: look.theme.minTap),
      child: Material(
        color: filled ? accent : look.scheme.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              look.theme.spaceLg,
              look.theme.spaceSm,
              look.theme.spaceLg,
              look.theme.spaceSm,
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: content),
          ),
        ),
      ),
    );
  }
}
