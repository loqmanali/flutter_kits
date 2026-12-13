/// Turns masked text back into the text as sent, for the reveal switch.
abstract final class SecretMasks {
  /// [text] with every mask in [secrets] (mask to raw value) replaced by the
  /// value it stands for. Text of another entry is left untouched because
  /// the masks differ.
  static String reveal(String text, Map<String, String> secrets) {
    if (secrets.isEmpty || !text.contains('«')) {
      return text;
    }
    var out = text;
    // Longest first: a mask never swallows part of a longer one.
    final masks = secrets.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final mask in masks) {
      out = out.replaceAll(mask, secrets[mask]!);
    }
    return out;
  }
}
