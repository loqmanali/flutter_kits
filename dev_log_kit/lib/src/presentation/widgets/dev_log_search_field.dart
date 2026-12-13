import 'package:material_ui/material_ui.dart';

import '../dev_log_context.dart';

/// The search box: the controller waits for a pause in typing.
class DevLogSearchField extends StatelessWidget {
  const DevLogSearchField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final look = context.devLook;
    final shape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(look.theme.radiusMd),
    );
    return TextField(
      controller: controller,
      onChanged: context.devLog.setSearch,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: context.devStrings.searchHint,
        hintMaxLines: 2,
        hintStyle: TextStyle(
          overflow: TextOverflow.visible,
          color: look.scheme.onSurfaceVariant,
        ),
        prefixIcon: const Icon(Icons.search_rounded),
        isDense: false,
        border: shape,
        enabledBorder: shape,
        constraints: BoxConstraints(minHeight: look.theme.minTap),
      ),
    );
  }
}
