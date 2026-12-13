import 'package:material_ui/material_ui.dart';

import 'controller_exports.dart';
import 'dev_log_scope.dart';
import 'strings/dev_log_strings.dart';
import 'theme/dev_log_code_colors.dart';
import 'theme/dev_log_look.dart';

/// Shorthand for what `DevLogHost` put above the screens.
extension DevLogContext on BuildContext {
  DevLogController get devLog => DevLogScope.controllerOf(this);
  DevLogStrings get devStrings => DevLogScope.stringsOf(this);
  DevLogLook get devLook => DevLogScope.lookOf(this);

  /// The code palette the tester chose.
  DevLogCodeColors get devCode =>
      devLook.theme.codeOf(devLog.settings.value.palette);
}
