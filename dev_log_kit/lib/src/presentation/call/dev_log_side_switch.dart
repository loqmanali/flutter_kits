import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// Request | Response: one side of a call at a time. Left to right.
class DevLogSideSwitch extends StatelessWidget {
  const DevLogSideSwitch({
    super.key,
    required this.response,
    required this.onChanged,
  });

  final bool response;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final s = context.devStrings;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(side: BorderSide(color: look.scheme.outline)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            for (final side in [false, true])
              Flexible(
                child: _Segment(
                  key: ValueKey(
                    'dev-log-side-${side ? 'response' : 'request'}',
                  ),
                  label: side ? s.tabResponse : s.tabRequest,
                  selected: side == response,
                  onTap: () => onChanged(side),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? look.scheme.primary : look.scheme.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.minTap,
              minWidth: theme.minTap,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                theme.spaceSm,
                theme.spaceXs,
                theme.spaceSm,
                theme.spaceXs,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: look.label.copyWith(
                    fontSize: 14,
                    color: selected
                        ? look.scheme.onPrimary
                        : look.scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
