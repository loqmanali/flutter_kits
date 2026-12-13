import 'package:material_ui/material_ui.dart';

import 'picker_sheet_text.dart';

/// {@template picker_sheet_option_tile}
/// A standard single-select row: a leading radio glyph that reflects
/// [isSelected], a bold [title], and an optional trailing [trailingText].
/// Use it for any single-select picker with plain rows.
/// {@endtemplate}
class PickerSheetOptionTile extends StatelessWidget {
  /// {@macro picker_sheet_option_tile}
  const PickerSheetOptionTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.multiSelect = false,
    this.trailingText,
    this.trailingTextStyle,
    super.key,
  });

  /// The option label.
  final String title;

  /// Whether this option is the current selection (drives the radio glyph).
  final bool isSelected;

  /// Tapped to choose this option.
  final VoidCallback onTap;

  /// Draws a checkbox instead of a radio. A radio promises "pick one and this
  /// closes"; a list the user is meant to tick several of has to say so.
  final bool multiSelect;

  /// Optional muted text on the trailing side (e.g. a quantity or an id).
  final String? trailingText;

  /// Overrides the default trailing text style (e.g. a monospace id). Merged
  /// over the default muted style.
  final TextStyle? trailingTextStyle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final trailingText = this.trailingText;
    return Semantics(
      // Without this the row reads as an unrelated icon plus some text, and
      // never announces whether it is the current selection.
      inMutuallyExclusiveGroup: !multiSelect,
      checked: isSelected,
      child: MergeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(
                  multiSelect
                      ? (isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded)
                      : (isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked),
                  size: 18,
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PickerSheetText(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                if (trailingText != null)
                  PickerSheetText(
                    trailingText,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ).merge(trailingTextStyle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
