// Which names are credentials.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('credentials, tokens and keys are recognised by name', () {
    const credentials = [
      'password',
      'newPassword',
      'otpCode',
      'otp',
      'cvv',
      'pwd',
      'user_password',
      'otp_code',
      'verificationCode',
    ];
    const tokens = [
      'access_token',
      'id_token',
      'client_secret',
      'accessToken',
      'refreshToken',
      'idToken',
      'nonce',
      'verificationToken',
      'pushToken',
      'Authorization',
      'Proxy-Authorization',
      'Cookie',
      'Set-Cookie',
      'X-App-Integrity',
      'x-amz-signature',
      'clientSecret',
      'x-api-key',
      '_token',
      r'$token',
    ];
    for (final k in credentials) {
      expect(KeyClassifier.classify(k), Sensitivity.credential, reason: k);
    }
    for (final k in tokens) {
      expect(KeyClassifier.classify(k), Sensitivity.token, reason: k);
    }
  });

  test('personal data and ids the tester troubleshoots with stay readable', () {
    const plain = [
      'tokenType',
      'tokenId',
      'tokens',
      'expiresIn',
      'promoCode',
      'countryCode',
      'errorCode',
      'contractNumber',
      'nationalId',
      'idNumber',
      'passportNumber',
      'cardNumber',
      'iban',
      'requestId',
      'X-Request-Id',
      'Idempotency-Key',
      'passengers',
      'compass',
      'phone',
      'email',
      'fullName',
      'dateOfBirth',
    ];
    for (final k in plain) {
      expect(KeyClassifier.classify(k), Sensitivity.none, reason: k);
    }
  });

  test('"code" is a credential in a request only', () {
    expect(
      KeyClassifier.classify('code', side: BodySide.request, value: '1234'),
      Sensitivity.credential,
    );
    // Recovery and connection codes are not digits only.
    expect(
      KeyClassifier.classify(
        'code',
        side: BodySide.request,
        value: 'ABCD-1234',
      ),
      Sensitivity.credential,
    );
    expect(
      KeyClassifier.classify(
        'code',
        side: BodySide.request,
        value: 'not a code!',
      ),
      Sensitivity.none,
    );
    expect(
      KeyClassifier.classify('code', side: BodySide.response, value: '1234'),
      Sensitivity.none,
    );
  });

  test('"...Masked" is no shortcut: only an explicit allow-list vouches', () {
    // The old rule let `tokenMasked: <real token>` through.
    expect(KeyClassifier.classify('tokenMasked'), Sensitivity.token);
    expect(KeyClassifier.classify('passwordMasked'), Sensitivity.credential);
    expect(
      KeyClassifier.classify(
        'tokenMasked',
        vouched: {KeyClassifier.normalize('tokenMasked')},
      ),
      Sensitivity.none,
    );
    final r = Redactor(maskedKeys: {'Token_Masked'});
    expect(r.scrubber().json({'tokenMasked': '•••1234'}, BodySide.response), {
      'tokenMasked': '•••1234',
    });
  });

  test('more names a backend may use', () {
    const hidden = [
      'second_factor',
      'candidate',
      'password',
      'access_token',
      'token',
      'secret',
      'totp_secret',
      'otpauth_uri',
      'connection_code',
      'new_code',
      'private_key',
      'password_hash',
      'recovery_codes',
      'recoveryCode',
      'twoFactorCode',
      'confirmationCode',
      'totp',
    ];
    for (final k in hidden) {
      expect(KeyClassifier.classify(k), isNot(Sensitivity.none), reason: k);
    }
    const readable = [
      'personal_access_token_id',
      'max_output_tokens',
      'prompt_tokens',
      'total_tokens',
      'max_tokens',
      'session_token_ttl_minutes',
      'tokens_revoked',
      'recovery_enabled',
      'failure_code',
      'area_code',
      'code_id',
      'sort_key',
      'secondFactorRequired',
      'twoFactorEnabled',
      'destination',
    ];
    for (final k in readable) {
      expect(KeyClassifier.classify(k), Sensitivity.none, reason: k);
    }
  });
}
