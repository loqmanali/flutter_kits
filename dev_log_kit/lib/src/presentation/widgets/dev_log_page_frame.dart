import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import 'dev_log_icon_button.dart';

/// A screen of the log: a header row (visible Back button, a title that
/// wraps, actions), then [body]. Not an `AppBar`: its title is a single
/// ellipsised line. The system back and the swipe-back close it as well.
class DevLogPageFrame extends StatelessWidget {
  const DevLogPageFrame({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.bottom,
    this.footer,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;

  /// Under the header (tabs).
  final Widget? bottom;

  /// Pinned under the body (the list's action bar).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    // No AppBar, so the status bar style is stated here: without it the
    // style of the screen the log was opened over stays (white on white).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: look.scheme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: look.scheme.surface,
        // A snack bar rises above it instead of covering its buttons.
        bottomNavigationBar: footer,
        body: SafeArea(
          bottom: footer == null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  theme.spaceXs,
                  theme.spaceXs,
                  theme.spaceXs,
                  theme.spaceXs,
                ),
                child: Row(
                  children: [
                    DevLogIconButton(
                      icon: Icons.arrow_back_rounded,
                      label: context.devStrings.back,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
              ?bottom,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
