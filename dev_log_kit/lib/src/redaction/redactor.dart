import 'dart:math';

import 'key_classifier.dart';
import 'scrubber.dart';

/// What the tester log hides, and nothing else: credentials. Authorization
/// and cookie headers, tokens, passwords, secrets, API keys, one-time codes,
/// signed link values and JWT bodies are masked; every other value, personal
/// data included, stays readable.
///
/// A [Redactor] is plain, sendable data (so it can cross into an isolate).
/// The work is done by the [Scrubber] it makes with [scrubber], which also
/// collects the raw credential values so the log's reveal switch can show
/// them again.
final class Redactor {
  /// Creates a redactor. Every token fingerprint is salted with [salt]
  /// (random per app session by default), so a fingerprint in a shared file
  /// cannot be used to guess a short secret.
  Redactor({String? salt, this.apiHost, Set<String> maskedKeys = const {}})
    : salt = salt ?? _sessionSalt,
      vouched = {for (final key in maskedKeys) KeyClassifier.normalize(key)};

  static final String _sessionSalt = _randomSalt();

  static String _randomSalt() {
    final random = Random.secure();
    return [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16)]
        .join();
  }

  /// Host of the API. A link to any other host may be pre-signed, so its
  /// long query values are masked as well.
  final String? apiHost;

  /// Salt of the fingerprints.
  final String salt;

  /// Normalized names of fields the API is known to mask already (an explicit
  /// allow-list): their values are shown as they are.
  final Set<String> vouched;

  /// A fresh scrubber: it masks, and remembers what it masked.
  Scrubber scrubber() => Scrubber(this);
}
