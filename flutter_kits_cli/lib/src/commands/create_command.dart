import 'package:mason_logger/mason_logger.dart';

import '../templates.g.dart';
import 'template_command.dart';

/// `fkit create <component...>` — a project-owned widget wrapping a kit widget.
///
/// Sits at the top level rather than under a group because it is the command
/// people reach for most: `fkit create app-button` should not need a noun in
/// front of it.
///
/// What it writes is a thin wrapper, not a fork of the kit's source. Copying
/// a widget like `AppButton` wholesale would drag in its theme and config
/// types, and a project that still uses widget_kit for anything else would then
/// hold two incompatible `WidgetKitTheme` types — one from the package, one
/// copied — that cannot both sit on a `ThemeData`.
class CreateCommand extends TemplateCreateCommand {
  CreateCommand(this._logger)
      : super(
          logger: _logger,
          templates: kComponents,
          noun: 'component',
          invocationPath: 'fkit create',
          listHint: 'fkit create --list',
        ) {
    argParser.addFlag(
      'list',
      abbr: 'l',
      negatable: false,
      help: 'List the available components and exit.',
    );
  }

  @override
  String get description => 'Create a project-owned widget from a kit widget.';

  @override
  int run() {
    if (argResults!.flag('list')) {
      return TemplateLsCommand(
        templates: kComponents,
        noun: 'component',
        createHint: 'fkit create <name>',
        logger: _logger,
      ).run();
    }
    return super.run();
  }

  final Logger _logger;
}
