import 'package:material_ui/material_ui.dart';

import '../controller_exports.dart';
import '../dev_log_context.dart';
import '../widgets/dev_log_icon_button.dart';

/// The search of a call's page: the field, which hit of how many, and the way
/// to the next one.
class DevLogFindBar extends StatelessWidget {
  const DevLogFindBar({
    super.key,
    required this.text,
    required this.match,
    required this.matches,
    required this.onChanged,
    required this.onStep,
    required this.onClose,
  });

  final TextEditingController text;
  final int match;
  final int matches;
  final ValueChanged<String> onChanged;
  final ValueChanged<int> onStep;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final theme = look.theme;
    final s = context.devStrings;
    final count = matches > 0
        ? LogFormat.isolate('${match + 1}/$matches')
        : text.text.trim().isEmpty
        ? ''
        : s.noMatchTitle;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        theme.spaceSm,
        0,
        theme.spaceSm,
        theme.spaceXs,
      ),
      child: Column(
        children: [
          TextField(
            key: const ValueKey('dev-log-find'),
            controller: text,
            autofocus: true,
            onChanged: onChanged,
            onSubmitted: (_) => onStep(1),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: s.find,
              hintMaxLines: 4,
              hintStyle: TextStyle(
                overflow: TextOverflow.visible,
                color: look.scheme.onSurfaceVariant,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(theme.radiusMd),
              ),
              suffixIcon: DevLogIconButton(
                icon: Icons.close_rounded,
                label: s.findClose,
                onPressed: onClose,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(count, style: look.meta)),
              DevLogIconButton(
                icon: Icons.keyboard_arrow_up_rounded,
                label: s.findPrevious,
                onPressed: matches == 0 ? null : () => onStep(-1),
              ),
              DevLogIconButton(
                icon: Icons.keyboard_arrow_down_rounded,
                label: s.findNext,
                onPressed: matches == 0 ? null : () => onStep(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
