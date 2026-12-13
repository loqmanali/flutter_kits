// Free text and links.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  late Scrubber s;
  setUp(() => s = redactor.scrubber());

  group('free text', () {
    test('bearer values, JWTs and name/value pairs inside text', () {
      final token = jwt({'sub': 'p_1', 'exp': 1796725800});
      final text = s.text(
        'DioException: GET https://api.example.com/me?token=abcdef123456 failed. '
        'Sent Authorization: Bearer mock-access-17-1837462910 and $token; '
        'body {"password":"S3cret!pass","phone":"+15550100000","otp": 4821} '
        r'nested "{\"refreshToken\":\"mock-refresh-9-123456789\"}" form password=hunter22&lang=ar',
      );
      for (final secret in [
        'abcdef123456',
        '1837462910',
        token,
        'S3cret!pass',
        '4821',
        'mock-refresh-9-123456789',
        'hunter22',
      ]) {
        expect(text, isNot(contains(secret)), reason: secret);
      }
      expect(text, contains('"phone":"+15550100000"'));
      expect(text, contains('lang=ar'));
    });

    test('truncated JSON: a nested object or array under a secret goes', () {
      const text =
          '{"user":{"name":"Tester"},"password":{"value":"deep-secret","hint":'
          '"h"},"client_secret":["one-secret","two-secret"],"_token":'
          '"abc-under-score","\$key":"dollar-secret","ok":"visible","tail":"x';
      final out = s.text(text);
      for (final hidden in [
        'deep-secret',
        'one-secret',
        'two-secret',
        'abc-under-score',
      ]) {
        expect(out, isNot(contains(hidden)), reason: hidden);
      }
      expect(out, contains('"name":"Tester"'));
      expect(out, contains('"ok":"visible"'));
    });

    test('a key with _, \$ and dots is still read as a key', () {
      final out = s.text(
        'user._token=aaaa1111bbbb and my_password: "pw-with-space x" end',
      );
      expect(out, isNot(contains('aaaa1111bbbb')));
      expect(out, isNot(contains('pw-with-space')));
    });

    test('"Basic information" is prose, a Basic credential is not', () {
      expect(
        s.text('Basic information about your plan'),
        'Basic information about your plan',
      );
      expect(
        s.text('Authorization failed: Bearer realm missing'),
        contains('Bearer realm'),
      );
      final out = s.text('sent Basic dXNlcjpwYXNzd29yZA== to the server');
      expect(out, isNot(contains('dXNlcjpwYXNzd29yZA')));
      expect(out, contains('Basic «redacted'));
    });

    test('ordinary text and flags are left alone', () {
      const html =
          '<html><body><h1>500 Error</h1><p>record not found</p></body></html>';
      expect(s.text(html), html);
      expect(s.text('short'), 'short');
      expect(
        s.text('passwordSet: true, tokenType: Bearer'),
        'passwordSet: true, tokenType: Bearer',
      );
    });
  });

  group('links', () {
    test('user and password never appear', () {
      expect(
        s.url('https://user:pa55@files.example.com/a/b.pdf'),
        'https://files.example.com/a/b.pdf',
      );
    });

    test('a pre-authenticated link loses its secret path segment', () {
      final out = s.url(
        'https://objectstorage.example.com/p/Zx81kQpT0aVb3Nn7LmWs/n/ns1/b/docs/o/id.jpg',
      );
      expect(out, isNot(contains('Zx81kQpT0aVb3Nn7LmWs')));
      expect(out, contains('/n/ns1/b/docs/o/id.jpg'));
    });

    test(
      'a path segment that looks random is hidden, ids and UUIDs are not',
      () {
        final out = s.url(
          'https://api.example.com/v1/files/a8Kd93jfL02kd9Fj3x/profiles/'
          '3f6c1c9e-0d3a-4f55-9a52-6b0a5c0d1e2f/items/12345/photo1234567890abcdef.jpg',
        );
        expect(out, isNot(contains('a8Kd93jfL02kd9Fj3x')));
        expect(
          out,
          contains('/profiles/3f6c1c9e-0d3a-4f55-9a52-6b0a5c0d1e2f/'),
        );
        expect(out, contains('/items/12345/'));
        expect(out, endsWith('photo1234567890abcdef.jpg'));
      },
    );

    test('query: secrets go, ordinary parameters stay, ";" separates too', () {
      final parts = s.urlParts(
        Uri.parse(
          'https://api.example.com/v1/search?type=A&at=2026-09-17T08%3A30&token=abc123def456;sig=99aa&from=1',
        ),
      );
      expect(
        parts.query,
        startsWith('type=A&at=2026-09-17T08%3A30&token=«redacted'),
      );
      expect(parts.query, isNot(contains('abc123def456')));
      expect(parts.query, isNot(contains('99aa')));
      expect(parts.query, endsWith('&from=1'));
    });

    test('a bare long query value is hidden, a bare short one is not', () {
      final out = s.urlParts(
        Uri.parse('https://api.example.com/x?a8Kd93jfL02kd9Fj3x'),
      );
      expect(out.query, startsWith('«redacted'));
      expect(
        s.urlParts(Uri.parse('https://api.example.com/x?debug')).query,
        'debug',
      );
    });

    test('a long value is hidden on another host, kept on the API host', () {
      final cursor = 'c' * 60;
      expect(
        s.url('https://api.example.com/x?cursor=$cursor'),
        endsWith('cursor=$cursor'),
      );
      expect(
        s.url('https://cdn.other.example/x?cursor=$cursor'),
        isNot(contains(cursor)),
      );
    });

    test('a malformed percent sequence in a name does not throw', () {
      expect(
        s.url('https://api.example.com/x?a%zz=1&b=%FF'),
        'https://api.example.com/x?a%25zz=1&b=%FF',
      );
      // A name that is valid percent-encoding but not valid UTF-8.
      expect(
        s.url('https://api.example.com/x?%FF=1&ok=2'),
        'https://api.example.com/x?%FF=1&ok=2',
      );
    });

    test('an OAuth code in a link is hidden, a short code is not', () {
      expect(
        s.url('https://api.example.com/cb?code=4a8f2c9e1b7d'),
        isNot(contains('4a8f2c9e1b7d')),
      );
      expect(s.url('https://api.example.com/c?code=SA'), endsWith('code=SA'));
    });
  });
}
