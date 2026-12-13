import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// The inside of a bottom sheet: a title (with an optional [action] beside
/// it) over [children], scrolling when the text is large.
class DevLogSheetFrame extends StatelessWidget {
  const DevLogSheetFrame({
    super.key,
    required this.title,
    required this.children,
    this.action,
  });

  final String title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.devLook.theme;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                theme.spaceLg,
                theme.spaceSm,
                theme.spaceLg,
                theme.spaceSm,
              ),
              // A wrap, not a row: at large text the action goes under the
              // title instead of pushing past the edge.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spaceMd,
                runSpacing: theme.spaceXs,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
            ...children,
            SizedBox(height: theme.spaceMd),
          ],
        ),
      ),
    );
  }
}
