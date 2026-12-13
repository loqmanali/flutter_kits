import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_clipboard.dart';
import '../widgets/dev_log_icon_button.dart';
import '../widgets/dev_log_share.dart';
import 'dev_log_call_view.dart';
import 'dev_log_side_switch.dart';

/// The bottom bar of a call: share, search, copy as cURL, and the side.
class DevLogCallDock extends StatelessWidget {
  const DevLogCallDock({
    super.key,
    required this.call,
    required this.controller,
    required this.view,
  });

  final ApiCall call;
  final DevLogController controller;
  final DevLogCallView view;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final s = context.devStrings;
    return Material(
      color: look.scheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            top: BorderSide(color: look.scheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.all(theme.spaceSm),
            child: SizedBox(
              width: double.infinity,
              // A wrap: at large text the switch goes under the actions.
              child: Wrap(
                textDirection: TextDirection.ltr,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: theme.spaceXs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.ltr,
                    children: [
                      Builder(
                        builder: (button) => DevLogIconButton(
                          icon: Icons.ios_share_rounded,
                          label: s.shareEntry,
                          onPressed: () => DevLogShare.text(
                            button,
                            controller.entryText(call),
                          ),
                        ),
                      ),
                      DevLogIconButton(
                        icon: Icons.search_rounded,
                        label: s.find,
                        onPressed: view.openFind,
                      ),
                      _Curl(
                        onTap: () => DevLogClipboard.copy(
                          context,
                          controller.curl(call),
                        ),
                      ),
                    ],
                  ),
                  DevLogSideSwitch(
                    response: view.value.response,
                    onChanged: (v) => view.side(response: v),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Curl extends StatelessWidget {
  const _Curl({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    return Tooltip(
      message: context.devStrings.copyCurl,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(look.theme.radiusSm),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: look.theme.minTap,
            minWidth: look.theme.minTap,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.ltr,
            children: [
              Icon(Icons.copy_rounded, size: 18, color: look.scheme.primary),
              SizedBox(width: look.theme.spaceXs),
              Text(
                'cURL',
                textDirection: TextDirection.ltr,
                style: look.label.copyWith(
                  fontSize: 13,
                  color: look.scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
