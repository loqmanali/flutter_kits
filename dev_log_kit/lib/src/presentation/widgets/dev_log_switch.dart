import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// The log's one switch. Off is a state of its own, not a greyed-out one: the
/// page's own fill, an accent-tinted edge and a solid thumb in the same tint.
class DevLogSwitch extends StatelessWidget {
  const DevLogSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final scheme = look.scheme;
    Color pick(Set<WidgetState> states, Color on, Color off) =>
        states.contains(WidgetState.selected) ? on : off;
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => pick(s, scheme.onPrimary, look.switchOff),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => pick(s, scheme.primary, scheme.surface),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => pick(s, scheme.primary, look.switchOff),
      ),
    );
  }
}
