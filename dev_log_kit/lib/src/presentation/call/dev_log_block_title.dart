import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';
import '../widgets/dev_log_clipboard.dart';
import '../widgets/dev_log_icon_button.dart';
import 'dev_log_call_items.dart';

/// The head of a dark block: fold chevron, name, and its own copy.
class DevLogBlockTitle extends StatelessWidget {
  const DevLogBlockTitle(this.item, {super.key, required this.onToggle});

  final DevLogTitleItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final s = context.devStrings;
    final name = switch (item.block) {
      DevLogBlock.headers => s.sectionHeaders(item.count ?? 0),
      DevLogBlock.body => s.sectionBody,
      DevLogBlock.error => s.sectionError,
    };
    final copy = item.copy;
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(
          child: Semantics(
            button: true,
            expanded: item.open,
            child: InkWell(
              key: ValueKey('dev-log-block-${item.block.name}'),
              onTap: item.block == DevLogBlock.error ? null : onToggle,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: theme.minTap),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    theme.spaceMd,
                    theme.spaceXs,
                    theme.spaceMd,
                    theme.spaceXs,
                  ),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      Icon(
                        item.open
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_right_rounded,
                        textDirection: TextDirection.ltr,
                        size: 20,
                        color: context.devCode.ink,
                      ),
                      SizedBox(width: theme.spaceSm),
                      Expanded(
                        child: Text(
                          name,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          style: look.label.copyWith(
                            fontSize: 15,
                            color: context.devCode.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (copy != null)
          DevLogIconButton(
            key: ValueKey('dev-log-copy-${item.block.name}'),
            icon: Icons.copy_rounded,
            label: s.copy,
            color: context.devCode.ink,
            onPressed: () => DevLogClipboard.copy(context, copy()),
          ),
      ],
    );
  }
}
