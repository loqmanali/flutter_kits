// Masks, JWT claims, JSON and the reveal map.
import 'dart:convert';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  late Scrubber s;
  setUp(() => s = redactor.scrubber());

  group('values', () {
    test('a token keeps its length and a salted fingerprint, never itself', () {
      const token = 'mock-access-17-1837462910';
      final shown = s.token(token);
      expect(shown, isNot(contains('1837462910')));
      expect(shown, contains('${token.length} chars'));
      expect(shown, matches(RegExp(r'#[0-9a-f]{8}»$')));
      expect(s.token(token), shown);
      expect(s.token('mock-access-18-1837462911'), isNot(shown));
      expect(s.secrets[shown], token);
    });

    test('fingerprints are salted per session', () {
      final other = Redactor(salt: 'another-session').scrubber();
      expect(
        other.token('mock-access-17-1837462910'),
        isNot(s.token('mock-access-17-1837462910')),
      );
      // Two default redactors of one session agree; the salt is random.
      expect(Redactor().salt, Redactor().salt);
      expect(Redactor().salt.length, greaterThanOrEqualTo(16));
    });

    test(
      'a credential shows nothing of itself and an empty one stays empty',
      () {
        final shown = s.hide(Sensitivity.credential, 'S3cret!pass');
        expect(shown, startsWith('«redacted #'));
        expect(shown, isNot(contains('S3cret')));
        expect(s.hide(Sensitivity.credential, ''), '');
        expect(s.token(''), '');
      },
    );

    test('a JWT shows exp, iat, iss and typ - never the subject', () {
      final token = jwt({
        'iss': 'example',
        'typ': 'access',
        'sub': 'subject_8812',
        'scope': 'member',
        'iat': 1796725000,
        'exp': 1796725800,
        'email': 'user@example.com',
      });
      final shown = s.token(token);
      expect(shown, startsWith('«redacted JWT'));
      expect(shown, contains('iss=example'));
      expect(shown, contains('typ=access'));
      expect(shown, contains('exp=2026-12-08T'));
      expect(shown, contains('iat=2026-12-08T'));
      for (final hidden in ['subject_8812', 'sub=', 'scope', 'user@']) {
        expect(shown, isNot(contains(hidden)));
      }
      for (final part in token.split('.')) {
        expect(shown, isNot(contains(part)));
      }
    });

    test('a huge timestamp claim does not throw', () {
      final shown = s.token(jwt({'exp': 1e30, 'iss': 'x'}));
      expect(shown, contains('iss=x'));
    });
  });

  group('JSON', () {
    test('a sign-up request: credentials hidden, everything else shown', () {
      final out = s.json({
        'phone': '+15550100000',
        'email': 'user@example.com',
        'fullName': 'Test User',
        'dateOfBirth': '1990-04-02',
        'nationalId': '0000000000',
        'password': 'S3cret!pass',
        'otpChallengeId': 'otp_41',
        'otpCode': '1234',
        'socialSignUpToken': 'sst_7d1e0f5a9c2b4e6d8a1c',
      }, BodySide.request) as Map<String, Object?>;
      expect('${out['password']}', startsWith('«redacted'));
      expect('${out['otpCode']}', startsWith('«redacted'));
      expect('${out['socialSignUpToken']}', startsWith('«redacted'));
      expect(out['phone'], '+15550100000');
      expect(out['email'], 'user@example.com');
      expect(out['fullName'], 'Test User');
      expect(out['dateOfBirth'], '1990-04-02');
      expect(out['nationalId'], '0000000000');
      expect(out['otpChallengeId'], 'otp_41');
      expect(jsonEncode(out), isNot(contains('S3cret!pass')));
      // The raw values are kept, per mask, for the reveal switch.
      expect(s.secrets.values, containsAll(['S3cret!pass', '1234']));
    });

    test('a nested object or array under a sensitive key is blanked', () {
      final out = s.json({
        'password': {'value': 'inside', 'hint': 'pet'},
        'secret': ['a-secret-one', 'b-secret-two'],
        'credentials': {'user': 'u', 'pass': 'p'},
        'ok': 'fine',
      }, BodySide.response) as Map<String, Object?>;
      expect('${out['password']}', startsWith('«redacted'));
      expect(out['secret'], everyElement(startsWith('«redacted')));
      expect('${out['credentials']}', startsWith('«redacted'));
      expect(out['ok'], 'fine');
      expect(jsonEncode(out), isNot(contains('inside')));
      expect(jsonEncode(out), isNot(contains('pet')));
    });

    test('an auth answer keeps its shape and loses both tokens', () {
      final out = s.json({
        'tokens': {
          'accessToken': 'mock-access-3-99120044',
          'refreshToken': 'mock-refresh-3-55310977',
          'tokenType': 'Bearer',
          'expiresIn': 900,
        },
        'passwordSet': true,
        'refreshToken': null,
      }, BodySide.response) as Map<String, Object?>;
      final tokens = out['tokens']! as Map;
      expect('${tokens['accessToken']}', startsWith('«redacted'));
      expect(tokens['tokenType'], 'Bearer');
      expect(tokens['expiresIn'], 900);
      expect(out['passwordSet'], true);
      expect(out['refreshToken'], isNull);
      expect(jsonEncode(out), isNot(contains('99120044')));
    });

    test('a long base64 or data: string becomes a size, not a blob', () {
      final blob = base64.encode(List<int>.filled(600, 7));
      final out = s.json({
        'photo': blob,
        'inline': 'data:image/png;base64,${'A' * 300}',
        'short': 'QUJDRA==',
        'prose': 'a' * 300 + ' words',
      }, BodySide.response) as Map<String, Object?>;
      expect(out['photo'], '«binary · ${blob.length} chars»');
      expect('${out['inline']}', startsWith('«binary · '));
      expect(out['short'], 'QUJDRA==');
      expect('${out['prose']}', startsWith('aaaa'));
    });

    test('a signed link in a value loses what makes it a key', () {
      final out = s.json({
        'uploadUrl': 'https://storage.example.com/u/img.jpg?X-Amz-Signature=9f2c1a7de4&X-Amz-Expires=900',
      }, BodySide.response) as Map<String, Object?>;
      expect('${out['uploadUrl']}', contains('X-Amz-Expires=900'));
      expect('${out['uploadUrl']}', isNot(contains('9f2c1a7de4')));
    });
  });

  group('headers', () {
    test('what identifies a call stays, what authorises it goes', () {
      final lines = {
        for (final h in s.headers({
          'X-Request-Id': '3f6c1c9e-0d3a-4f55-9a52-6b0a5c0d1e2f',
          'Authorization': 'Bearer mock-access-17-1837462910',
          'Accept-Language': 'ar',
          'X-App-Integrity': 'eyAttestationTokenValue0123456789',
          'Cookie': 'session=abc123; theme=dark',
          'content-length': 82,
        }))
          h.name: h.value,
      };
      expect(lines['Authorization'], startsWith('Bearer «redacted'));
      expect(lines['Authorization'], isNot(contains('1837462910')));
      expect(lines['X-App-Integrity'], startsWith('«redacted'));
      expect(lines['Cookie'], isNot(contains('abc123')));
      expect(lines['Cookie'], isNot(contains('dark')));
      expect(lines['Cookie'], contains('session='));
      expect(lines['X-Request-Id'], '3f6c1c9e-0d3a-4f55-9a52-6b0a5c0d1e2f');
      expect(lines['Accept-Language'], 'ar');
      expect(lines['content-length'], '82');
    });

    test('sorted; response lists joined; Set-Cookie keeps its attributes', () {
      final lines = s.headers({
        'set-cookie': ['sid=s3cr3tvalue; Path=/; HttpOnly'],
        'content-type': ['application/json'],
        'authorization': 'Basic dXNlcjpwYXNz',
      });
      expect(lines.map((h) => h.name), [
        'authorization',
        'content-type',
        'set-cookie',
      ]);
      expect(lines[0].value, startsWith('Basic «redacted'));
      expect(lines[2].value, contains('; Path=/; HttpOnly'));
      expect(lines[2].value, isNot(contains('s3cr3tvalue')));
    });
  });

  test('reveal puts every raw value back and touches nothing else', () {
    final text = jsonEncode(
      s.json({'password': 'S3cret!pass', 'phone': '+966'}, BodySide.request),
    );
    final back = SecretMasks.reveal(text, s.secrets);
    expect(back, jsonEncode({'password': 'S3cret!pass', 'phone': '+966'}));
    expect(SecretMasks.reveal('no masks', s.secrets), 'no masks');
  });
}
