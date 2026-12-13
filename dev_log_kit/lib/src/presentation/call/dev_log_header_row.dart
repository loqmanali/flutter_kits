import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// A header's name over its value, in a dark block.
class DevLogHeaderRow extends StatelessWidget {
  const DevLogHeaderRow({
    super.key,
    required this.name,
    required this.value,
    required this.textSize,
  });

  final String name;
  final String value;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final colors = context.devCode;
    final style = look.mono.copyWith(fontSize: textSize);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(top: BorderSide(color: colors.rule)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          theme.spaceMd,
          theme.spaceSm,
          theme.spaceMd,
          theme.spaceSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: style.copyWith(
                color: colors.key,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              value,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: style.copyWith(
                color: value.contains('«redacted') ? colors.masked : colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
