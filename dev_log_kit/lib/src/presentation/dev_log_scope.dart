import 'package:material_ui/material_ui.dart';

import 'controller_exports.dart';
import 'strings/dev_log_strings.dart';
import 'theme/dev_log_look.dart';
import 'theme/dev_log_theme.dart';

/// What every screen of the log reads from above: the controller, the words
/// and the look. Put once by `DevLogHost`, above the Navigator, so the pages
/// it pushes see it too.
class DevLogScope extends InheritedWidget {
  const DevLogScope({
    super.key,
    required this.controller,
    required this.strings,
    required this.theme,
    required super.child,
  });

  final DevLogController controller;
  final DevLogStrings strings;

  /// The host's own theme, or null to read the `ThemeData` extension.
  final DevLogTheme? theme;

  static DevLogScope _of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DevLogScope>();
    assert(scope != null, 'DevLogHost is missing above this widget');
    return scope!;
  }

  /// The controller (never rebuilds the caller).
  static DevLogController controllerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DevLogScope>()!.controller;

  static DevLogStrings stringsOf(BuildContext context) => _of(context).strings;

  static DevLogLook lookOf(BuildContext context) {
    final theme =
        _of(context).theme ??
        Theme.of(context).extension<DevLogTheme>() ??
        DevLogTheme.defaults;
    return DevLogLook.resolve(Theme.of(context).colorScheme, theme);
  }

  @override
  bool updateShouldNotify(DevLogScope old) =>
      controller != old.controller ||
      strings != old.strings ||
      theme != old.theme;
}
