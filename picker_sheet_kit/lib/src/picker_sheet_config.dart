import 'package:flutter/widgets.dart';

/// Host-app hooks for `picker_sheet_kit`.
///
/// The kit draws all of its own chrome from the ambient [ThemeData], so it
/// needs no configuration to work. Two things, though, genuinely belong to the
/// app around it: how a string is cleaned before it is drawn, and what a failed
/// typeahead search says in the user's language. Both fall back to sane
/// behaviour when left unset.
///
/// Set them once during boot:
///
/// ```dart
/// PickerSheetKit.textSanitizer = AppTextSanitizer.clean;
/// PickerSheetKit.searchFailedLabel =
///     (context, error) => context.l10n.sh_search_failed(readableError(context, error));
/// ```
class PickerSheetKit {
  PickerSheetKit._();

  // ponytail: two static hooks set once at boot, not an InheritedWidget — the
  // kit has no scope widget to hang one on, and nothing here varies per subtree.

  /// Applied to every string the kit renders. Defaults to the string itself.
  static String Function(String text)? textSanitizer;

  /// Builds the caption shown when a `TypeaheadPickerSheet` search throws.
  /// Defaults to `Search failed: <error>`.
  static String Function(BuildContext context, Object error)? searchFailedLabel;
}
