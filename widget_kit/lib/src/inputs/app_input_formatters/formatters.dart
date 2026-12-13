part of '../app_input_formatters.dart';

// The individual TextInputFormatter implementations.

/// Keeps the characters matching [allowed] and drops the rest.
///
/// Prefer this over [SmartInputFormatter] for anything the user types or
/// pastes: rejecting the whole edit means a single stray character (a
/// keyboard that auto-inserts a space after ".", a newline in a pasted
/// value) reverts everything, which reads as "the field is frozen".
///
/// [allowed] must be a *character* class — `allow` keeps matched substrings,
/// so an anchored whole-string pattern matches nothing and empties the field.
TextInputFormatter _filtering(
  RegExp allowed,
  String message, {
  OnErrorCallback? onError,
  InputValidationCallbacks? callbacks,
  String? validationType,
}) {
  final filter = FilteringTextInputFormatter.allow(allowed);
  if (onError == null && callbacks == null) return filter;
  return TextInputFormatter.withFunction((oldValue, newValue) {
    final filtered = filter.formatEditUpdate(oldValue, newValue);
    if (filtered.text != newValue.text) {
      onError?.call(message);
      callbacks?._callCallback(validationType);
    }
    return filtered;
  });
}

/// Capitalizes first letter of each word
class CapitalizeFirstLetterFormatter extends TextInputFormatter {
  const CapitalizeFirstLetterFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final buffer = StringBuffer();
    bool capitalizeNext = true;

    for (int i = 0; i < newValue.text.length; i++) {
      final char = newValue.text[i];
      buffer.write(capitalizeNext ? char.toUpperCase() : char);
      capitalizeNext = char == ' ';
    }

    return newValue.copyWith(text: buffer.toString());
  }
}

/// Converts to lowercase
class LowercaseFormatter extends TextInputFormatter {
  const LowercaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toLowerCase());
  }
}

/// Converts to uppercase
class UppercaseFormatter extends TextInputFormatter {
  const UppercaseFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 🔨 Custom Builder
// ─────────────────────────────────────────────────────────────────────────────
