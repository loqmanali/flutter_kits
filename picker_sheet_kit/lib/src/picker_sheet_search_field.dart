import 'package:material_ui/material_ui.dart';

import 'no_auto_space_formatter.dart';

/// {@template picker_sheet_search_field}
/// The boxed search field used as a [PickerSheetScaffold] header: a rounded
/// surface box with a leading icon and a borderless-looking text field inside.
///
/// Stateless and controlled — the host owns the [controller], the debounce, and
/// what [onChanged] does (filter a provider, fire a server search, …).
///
/// The inner field's border, hint and focus colours are read from the ambient
/// [InputDecorationTheme] so it matches every other input in the host app.
/// {@endtemplate}
class PickerSheetSearchField extends StatelessWidget {
  /// {@macro picker_sheet_search_field}
  const PickerSheetSearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.leadingIcon = Icons.search_rounded,
    this.trailing,
    this.autofocus = true,
    super.key,
  });

  /// The text controller owned by the host sheet.
  final TextEditingController controller;

  /// Placeholder shown when the field is empty.
  final String hintText;

  /// Fired on every keystroke (raw). Debounce in the host as needed.
  final ValueChanged<String> onChanged;

  /// Leading icon — defaults to a search glyph.
  final IconData leadingIcon;

  /// Optional trailing widget (e.g. an in-flight progress spinner).
  final Widget? trailing;

  /// Whether to focus the field as soon as the sheet opens.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final inputTheme = theme.inputDecorationTheme;

    final borderColor =
        inputTheme.enabledBorder?.borderSide.color ?? colors.outline;
    final focusedBorderColor =
        inputTheme.focusedBorder?.borderSide.color ?? colors.primary;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: borderColor),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: colors.outline.withValues(alpha: 0.12)),
        ),
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          autofocus: autofocus,
          // Drop only the space the keyboard glues onto "." — suggestions and
          // autocorrect stay on.
          inputFormatters: const [NoAutoSpaceFormatter()],
          style: TextStyle(fontSize: 14, color: colors.onSurface),
          cursorColor: colors.primary,
          keyboardAppearance: theme.brightness,
          onChanged: onChanged,
          decoration: InputDecoration(
            // The rounded box above already carries the fill; the field itself
            // must stay clear of it.
            filled: true,
            fillColor: Colors.transparent,
            hintText: hintText,
            hintStyle: (inputTheme.hintStyle ?? theme.textTheme.bodySmall)
                ?.copyWith(
                  fontSize: 12,
                  color: inputTheme.hintStyle?.color ?? colors.onSurfaceVariant,
                ),
            prefixIcon: Icon(
              leadingIcon,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            suffixIcon: trailing,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: border,
            enabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: focusedBorderColor, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
