import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../domain/header_line.dart';
import 'body_side.dart';
import 'header_scrubber.dart';
import 'jwt_claims.dart';
import 'key_classifier.dart';
import 'redactor.dart';
import 'sensitivity.dart';
import 'text_scrubber.dart';
import 'url_scrubber.dart';

/// One masking pass: hides credentials in JSON, text, links, headers and
/// form fields, and collects what it hid in [secrets] (mask to raw value).
/// Use one scrubber per captured thing and keep [secrets] with the entry.
final class Scrubber {
  /// Creates a scrubber for [redactor].
  Scrubber(this.redactor);

  /// The rules and the salt.
  final Redactor redactor;

  /// The raw value behind every mask this scrubber wrote.
  final Map<String, String> secrets = {};

  static final _base64 = RegExp(r'^[A-Za-z0-9+/_-]+={0,2}$');
  static const _longString = 256;
  static const _maxDepth = 40;

  /// Short salted fingerprint of [value].
  String fingerprint(String value) => sha256
      .convert(utf8.encode('${redactor.salt}:$value'))
      .toString()
      .substring(0, 8);

  /// [value] hidden the way [how] says; a value that is empty stays empty.
  String hide(Sensitivity how, String value) {
    if (how == Sensitivity.none || value.trim().isEmpty) {
      return value;
    }
    final print = fingerprint(value);
    final String mask;
    if (how == Sensitivity.credential) {
      mask = '«redacted #$print»';
    } else {
      final trimmed = value.trim();
      final claims = JwtClaims.describe(trimmed);
      mask = claims == null
          ? '«redacted · ${trimmed.length} chars · #$print»'
          : '«redacted JWT · $claims · #$print»';
    }
    secrets[mask] = value;
    return mask;
  }

  /// A token: gone, but its length and a fingerprint stay.
  String token(String value) => hide(Sensitivity.token, value);

  /// How [key] is hidden, with this redactor's allow-list.
  Sensitivity classify(
    String key, {
    BodySide side = BodySide.response,
    Object? value,
  }) => KeyClassifier.classify(
    key,
    side: side,
    value: value,
    vouched: redactor.vouched,
  );

  // ------------------------------------------------------------------- JSON

  /// A copy of a decoded JSON [value] with every credential hidden. The copy
  /// holds maps, lists, strings, numbers, booleans and nulls only. A nested
  /// object or array under a sensitive key is blanked whole.
  Object? json(Object? value, BodySide side) => _walk(value, side, 0);

  Object? _walk(Object? v, BodySide side, int depth) {
    if (depth > _maxDepth) {
      return '«too deep»';
    }
    if (v == null || v is num || v is bool) {
      return v;
    }
    if (v is String) {
      return string(v);
    }
    if (v is Map) {
      return <String, Object?>{
        for (final e in v.entries)
          '${e.key}': _field('${e.key}', e.value, side, depth + 1),
      };
    }
    if (v is Iterable) {
      return [for (final x in v) _walk(x, side, depth + 1)];
    }
    return text('$v');
  }

  Object? _field(String key, Object? value, BodySide side, int depth) {
    final how = classify(key, side: side, value: value);
    // `tokens: {accessToken, refreshToken}` keeps its shape; a bare list of
    // tokens under that name (or `deviceTokens`) does not. A count
    // (`total_tokens: 120`) is a number and stays.
    final name = KeyClassifier.normalize(key);
    final tokenList =
        name.endsWith('tokens') &&
        !redactor.vouched.contains(name) &&
        (value is Iterable && (name == 'tokens' || value.any(_isText)) ||
            value is String && num.tryParse(value) == null);
    if (how == Sensitivity.none && !tokenList) {
      return _walk(value, side, depth);
    }
    // `passwordSet: true` is a fact about a secret, not the secret.
    if (value == null || value is bool) {
      return value;
    }
    final effective = tokenList ? Sensitivity.token : how;
    if (value is Iterable) {
      return [
        for (final x in value)
          hide(
            x is String || x is num ? effective : Sensitivity.credential,
            '$x',
          ),
      ];
    }
    return hide(value is Map ? Sensitivity.credential : effective, '$value');
  }

  static bool _isText(Object? v) => v is String;

  /// One string leaf of a JSON document: a link is cleaned, a blob is only
  /// counted, anything else is scrubbed as text.
  String string(String v) {
    if (v.length > _longString &&
        (v.startsWith('data:') || _base64.hasMatch(v))) {
      return '«binary · ${v.length} chars»';
    }
    return _looksLikeUrl(v) ? url(v) : text(v);
  }

  static bool _looksLikeUrl(String v) =>
      v.length > 10 &&
      (v.startsWith('https://') || v.startsWith('http://')) &&
      !v.contains(' ');

  // ------------------------------------------------------------------- rest

  /// Free text (an HTML error page, an exception message, a body that is not
  /// valid JSON): links are cleaned, and bearer values, JWTs and structured
  /// pairs under a sensitive name are hidden, nested objects included.
  String text(String input) => TextScrubber(this).scrub(input);

  /// A link without what makes it a key.
  String url(String raw) => UrlScrubber(this).clean(raw);

  /// [uri] in the three parts the log keeps, each one cleaned.
  ({String origin, String path, String query}) urlParts(Uri uri) =>
      UrlScrubber(this).parts(uri);

  /// Request or response headers, sorted by name, credentials hidden.
  List<HeaderLine> headers(Map<String, Object?> raw) =>
      HeaderScrubber(this).scrub(raw);

  /// One field of a multipart or URL-encoded form the app sends.
  String formField(String name, String value) {
    final how = classify(name, side: BodySide.request, value: value);
    return how == Sensitivity.none ? string(value) : hide(how, value);
  }
}
