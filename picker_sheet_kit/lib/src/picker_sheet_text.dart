import 'package:flutter/widgets.dart';

import 'picker_sheet_config.dart';

/// [Text] that runs the host app's [PickerSheetKit.textSanitizer] first.
///
/// Internal to the kit — every label it draws goes through here so a host that
/// sanitizes its copy keeps doing so inside these sheets.
class PickerSheetText extends StatelessWidget {
  const PickerSheetText(this.data, {this.style, this.textAlign, super.key});

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    PickerSheetKit.textSanitizer?.call(data) ?? data,
    style: style,
    textAlign: textAlign,
  );
}
