import 'package:flutter/services.dart';

/// Drops the space some keyboards append on their own right after punctuation
/// ("qa" + "." arrives as `qa. `), which turns a typed query into one with a
/// stray space in the middle as soon as the user keeps typing.
///
/// Only the *glued* form is dropped: the keyboard commits the punctuation and
/// its space together, so the edit inserts more than one character at once. A
/// space the user presses arrives on its own and is always kept — this never
/// stops anyone from typing a space themselves.
class NoAutoSpaceFormatter extends TextInputFormatter {
  const NoAutoSpaceFormatter();

  static final _punctuation = RegExp(r'[.,!?;:]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final inserted = newValue.text.length - oldValue.text.length;
    if (inserted < 2 || !newValue.text.endsWith(' ')) return newValue;
    // Typing only — leave edits made in the middle of the text alone.
    if (newValue.selection.baseOffset != newValue.text.length) return newValue;

    final body = newValue.text.substring(0, newValue.text.length - 1);
    if (body.isEmpty || !_punctuation.hasMatch(body[body.length - 1])) {
      return newValue;
    }
    return TextEditingValue(
      text: body,
      selection: TextSelection.collapsed(offset: body.length),
    );
  }
}
