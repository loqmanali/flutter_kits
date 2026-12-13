import 'body_side.dart';
import 'sensitivity.dart';

/// Decides by field name which values are credentials. A new field that
/// follows the naming (`...Token`, `...Password`, `...Secret`) is covered on
/// its own; everything else, personal data included, stays readable.
abstract final class KeyClassifier {
  static final _notAlnum = RegExp('[^a-z0-9]');
  static final _codeShape = RegExp(r'^[A-Za-z0-9_-]{3,32}$');

  /// `user[pin]`, `data.pin`: the last part names the value too.
  static final _nesting = RegExp(r'[\[\].]+');

  /// `pin` alone is too short to search for inside a name (`spin`, `mapping`).
  static final _pinName = RegExp(
    r'^(new|old|current|confirm|confirmed|user|login|card|x)?pin'
    r'(code|confirmation)?$',
  );

  /// Not any `...otp`: `verifyOtp: ApiFailure` names an operation.
  static final _otpName = RegExp(
    r'^(new|user|login|email|phone|mobile|sms|whatsapp|x)otp$',
  );

  static final _escape = RegExp('%([0-9A-Fa-f]{2})');

  /// [name] with its `%5B` escapes read. Only ASCII matters to the rules, and
  /// unlike `Uri.decodeComponent` this cannot throw on a stray `%`.
  static String unescape(String name) => name.replaceAllMapped(
    _escape,
    (m) => String.fromCharCode(int.parse(m[1]!, radix: 16)),
  );

  /// Lower-case letters and digits only: `X-Api-Key` and `xApiKey` agree.
  static String normalize(String key) =>
      key.toLowerCase().replaceAll(_notAlnum, '');

  static const _credentials = {
    'password',
    'passcode',
    'pass',
    'pwd',
    'pin',
    'otp',
    'otpcode',
    'onetimepassword',
    'onetimecode',
    'smscode',
    'verificationcode',
    'securitycode',
    'cvv',
    'cvc',
    'cvv2',
    'cvc2',
    'cardsecuritycode',
    'newcode',
    'totp',
    'candidate',
    'secondfactor',
  };

  /// One-time and pairing codes by what they are called: a recovery code, a
  /// connection code, a confirmation code, a two-factor code.
  static const _codeFamilies = [
    'verificationcode',
    'confirmationcode',
    'recoverycode',
    'connectioncode',
    'invitationcode',
    'invitecode',
    'pairingcode',
    'backupcode',
    'twofactor',
    'secondfactor',
    'mfacode',
    'totpcode',
  ];

  static const _tokens = {
    'authorization',
    'proxyauthorization',
    'nonce',
    'assertion',
    'clientassertion',
    'signature',
    'sig',
    'secret',
    'jwt',
    'bearer',
    'credentials',
    'authcode',
    'authorizationcode',
    'xappintegrity',
    'attestation',
    'cookie',
    'setcookie',
    'sessionid',
    'authentication',
    'xauthentication',
    'xauth',
  };

  /// Keys that open something, whatever stands before them.
  static const _keySuffixes = [
    'authorization',
    'authkey',
    'sessionkey',
    'subscriptionkey',
    'accesskey',
  ];

  /// Names with "token" in them that describe a token and are not one.
  static const _tokenFacts = {'tokens'};
  static const _factSuffixes = [
    'type',
    'id',
    'kind',
    'required',
    'enabled',
    'status',
    'method',
    'enrolled',
    'revoked',
    'invalidated',
    'tokens',
  ];

  /// Words that make a name a fact about a secret (a lifetime, a count).
  static const _factWords = [
    'expires',
    'expiry',
    'ttl',
    'seconds',
    'minutes',
    'count',
    'length',
    'lifetime',
  ];

  static bool _isFact(String n) =>
      _factSuffixes.any(n.endsWith) || _factWords.any(n.contains);

  /// Query parameters of signed links (beside the names above).
  static const _signedParams = {
    'policy',
    'keypairid',
    'key',
    'accesskey',
    'auth',
    'hash',
    'hmac',
  };

  static bool _isCredential(String n) =>
      _credentials.contains(n) ||
      (_codeFamilies.any(n.contains) && !_isFact(n)) ||
      n.contains('password') ||
      n.contains('passcode') ||
      n.contains('passwd') ||
      n.contains('passphrase') ||
      _pinName.hasMatch(n) ||
      n.endsWith('pwd') ||
      _otpName.hasMatch(n) ||
      n.endsWith('otpcode') ||
      n.endsWith('cvv') ||
      n.endsWith('cvc');

  static bool _isToken(String n) {
    if (_tokens.contains(n)) {
      return true;
    }
    if (n.startsWith('otpauth') || n.startsWith('totp')) {
      return !_isFact(n);
    }
    if (n.contains('secret') ||
        n.contains('apikey') ||
        n.contains('privatekey') ||
        n.endsWith('signature') ||
        _keySuffixes.any(n.endsWith) ||
        n.endsWith('credential')) {
      return true;
    }
    if (!n.contains('token') || _tokenFacts.contains(n)) {
      return false;
    }
    return !_isFact(n);
  }

  /// How the value of a field named [key] is hidden. A nested name
  /// (`user[pin]`, `data.pin`) is judged whole and by its last part. [value] and [side]
  /// matter for `code` only: in a request, a bare `code` of 3 to 32 letters,
  /// digits, `_` or `-` is a verification, recovery or connection code. [vouched] holds normalized names the API is
  /// known to have masked already (an explicit allow-list: there is no
  /// "ends with masked" shortcut, which let `tokenMasked: <real token>`
  /// through).
  static Sensitivity classify(
    String key, {
    BodySide side = BodySide.response,
    Object? value,
    Set<String> vouched = const {},
  }) {
    final whole = normalize(key);
    if (whole.isEmpty || vouched.contains(whole)) {
      return Sensitivity.none;
    }
    final how = _byName(whole, side, value);
    if (how != Sensitivity.none) {
      return how;
    }
    final parts = key.split(_nesting).where((p) => p.isNotEmpty).toList();
    if (parts.length < 2) {
      return Sensitivity.none;
    }
    final last = normalize(parts.last);
    return vouched.contains(last)
        ? Sensitivity.none
        : _byName(last, side, value);
  }

  static Sensitivity _byName(String n, BodySide side, Object? value) {
    if (_isCredential(n)) {
      return Sensitivity.credential;
    }
    if (_isToken(n)) {
      return Sensitivity.token;
    }
    if (side == BodySide.request &&
        n == 'code' &&
        (value is num || (value is String && _codeShape.hasMatch(value)))) {
      return Sensitivity.credential;
    }
    return Sensitivity.none;
  }

  /// True for a query parameter of a signed link.
  static bool isSignedParam(String key) =>
      _signedParams.contains(normalize(key));
}
