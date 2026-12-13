import 'package:flutter_test/flutter_test.dart';
import 'package:logging_kit/logging_kit.dart';

void main() {
  late List<String> captured;

  setUp(() {
    captured = <String>[];
    AppLogger.reset();
    AppLogger.setEnabled(true);
    AppLogger.setLevel(AppLogLevel.debug);
    AppLogger.setLogHandler((level, message, error, stackTrace) {
      captured.add(message);
    });
  });

  tearDown(AppLogger.reset);

  group('redactHttpValue', () {
    test('redacts a matching key nested inside a list inside a map', () {
      final body = {
        'user': {
          'items': [
            {'password': 'secret1', 'name': 'ok'},
            {'token': 'secret2'},
          ],
        },
      };

      final redacted = redactHttpValue(
        body,
        HttpLogPolicy.defaultRedactKeys,
      ).toString();

      expect(redacted, isNot(contains('secret1')));
      expect(redacted, isNot(contains('secret2')));
      expect(redacted, contains('***'));
      expect(redacted, contains('ok')); // non-redacted sibling survives
    });

    test('does not redact a status-code-shaped key named differently', () {
      final body = {'statusCode': 404, 'code': 'abc'};
      final redacted =
          redactHttpValue(body, HttpLogPolicy.defaultRedactKeys) as Map;
      expect(redacted['statusCode'], 404); // untouched: not an exact match
      expect(redacted['code'], '***'); // exact match on the documented list
    });
  });

  group('redactQueryString', () {
    test('redacts only the matching key, leaves others intact', () {
      final out = redactQueryString(
        'password=abc123&page=2',
        HttpLogPolicy.defaultRedactKeys,
      );
      expect(out, 'password=***&page=2');
    });
  });

  group('formatHttpBody truncation', () {
    test('caps pretty-printed output to maxBodyLines with a count marker', () {
      final body = List.generate(60, (i) => {'i': i});
      const policy = HttpLogPolicy(maxBodyLines: 10);

      final out = formatHttpBody(body, policy);
      final lines = out.split('\n');

      expect(lines.last, matches(RegExp(r'^… \d+ more lines not printed$')));
      // maxBodyLines of content + 1 marker line.
      expect(lines.length, 11);
    });

    test('maxBodyChars truncates the raw body before formatting', () {
      final huge = 'x' * 10000;
      const policy = HttpLogPolicy(maxBodyChars: 4000);

      final out = formatHttpBody(huge, policy);

      // Capped near maxBodyChars (plus the trailing ellipsis), nowhere near
      // the original 10,000 chars — the guard ran before any formatting.
      expect(out.length, lessThan(4100));
      expect(out, endsWith('…'));
    });
  });

  group('HttpLogger.logRequest/logResponse summary lines', () {
    test('request summary matches the documented format', () {
      HttpLogger.logRequest(
        HttpLogRequest(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/orders?page=1'),
        ),
      );

      expect(captured, ['→ GET /orders?page=1']);
    });

    test('response summary includes status, timing and size', () {
      HttpLogger.logResponse(
        HttpLogResponse(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/orders?page=1'),
          statusCode: 200,
          duration: const Duration(milliseconds: 394),
          body: 'ok',
        ),
      );

      expect(captured.first, '← 200 GET /orders?page=1 · 394ms · 2B');
    });
  });

  group('login body redaction end-to-end', () {
    test('a login request body never leaks the password', () {
      HttpLogger.logRequest(
        HttpLogRequest(
          method: 'POST',
          uri: Uri.parse('https://api.example.com/login'),
          body: {'phone': '5551234', 'password': 'secret'},
        ),
      );

      final all = captured.join('\n');
      expect(all, isNot(contains('secret')));
      expect(all, contains('***'));
    });
  });

  group('HttpLogPolicy(enabled: false)', () {
    test('logRequest/logResponse/logError emit nothing', () {
      const policy = HttpLogPolicy(enabled: false);
      final uri = Uri.parse('https://api.example.com/x');

      HttpLogger.logRequest(
        HttpLogRequest(method: 'GET', uri: uri, body: {'a': 1}),
        policy: policy,
      );
      HttpLogger.logResponse(
        HttpLogResponse(
          method: 'GET',
          uri: uri,
          statusCode: 200,
          duration: Duration.zero,
          body: {'a': 1},
        ),
        policy: policy,
      );
      HttpLogger.logError(
        HttpLogError(
          method: 'GET',
          uri: uri,
          duration: Duration.zero,
          error: Exception('boom'),
        ),
        policy: policy,
      );

      expect(captured, isEmpty);
    });
  });

  group('default redact keys', () {
    test('cover camelCase and confirm/old password spellings', () {
      const keys = [
        'accessToken',
        'refreshToken',
        'legacyAccessToken',
        'actionToken',
        'pushToken',
        'pushFid',
        'voipToken',
        'fcmToken',
        'newPassword',
        'oldPassword',
        'currentPassword',
        'passwordHash',
        'confirmPassword',
        'passwordConfirmation',
        'cardNumber',
        'confirm_password',
        'old_password',
      ];
      final out = redactHttpValue({
        for (final k in keys) k: 'leak-$k',
      }, HttpLogPolicy.defaultRedactKeys).toString();

      expect(out, isNot(contains('leak-')));
    });

    test('leave email and phone readable', () {
      final out = redactHttpValue({
        'email': 'a@b.c',
        'phone': '555',
      }, HttpLogPolicy.defaultRedactKeys);
      expect(out, {'email': 'a@b.c', 'phone': '555'});
    });
  });

  test('redactQueryString keeps a pair whose key is not decodable', () {
    for (final text in ['width: 100%;x=1', '%FF=1']) {
      expect(redactQueryString(text, HttpLogPolicy.defaultRedactKeys), text);
    }
  });

  group('formatHttpBody with a decoded Map/List over maxBodyChars', () {
    const policy = HttpLogPolicy(maxBodyChars: 100, maxBodyLines: 10);

    test('pretty-prints, redacts and caps by lines', () {
      final out = formatHttpBody({
        'password': 'hunter2',
        'items': List.generate(60, (i) => i),
      }, policy);

      expect(out, isNot(contains('hunter2')));
      expect(out.split('\n'), hasLength(11));
      expect(out, endsWith('more lines not printed'));
    });

    test('does not throw on a value JSON cannot encode', () {
      final out = formatHttpBody([DateTime.utc(2026), 'x' * 200], policy);
      expect(out, contains('2026-01-01'));
    });
  });

  test('HttpLogError without an error logs only the summary line', () {
    final errors = <Object?>[];
    AppLogger.setLogHandler((level, message, error, stackTrace) {
      captured.add(message);
      errors.add(error);
    });

    HttpLogger.logError(
      HttpLogError(
        method: 'GET',
        uri: Uri.parse('https://api.example.com/x'),
        statusCode: 500,
        duration: Duration.zero,
      ),
    );

    expect(captured, ['✗ 500 GET /x · 0ms']);
    expect(errors, [null]);
  });

  group('a String body over maxBodyChars', () {
    const policy = HttpLogPolicy(maxBodyChars: 60);
    String format(String body) => formatHttpBody(body, policy);

    test('that is JSON is redacted before it is cut', () {
      final out = format(
        '{"password":"hunter2","a":{"accessToken":"tok123"},'
        '"pad":"${'x' * 200}"}',
      );

      expect(out, isNot(contains('hunter2')));
      expect(out, isNot(contains('tok123')));
      expect(out, contains('***'));
      expect(out, endsWith('…'));
    });

    test('that is form-encoded is redacted before it is cut', () {
      final out = format(
        'password=hunter2&access%5Ftoken=tok123&pad=${'x' * 200}',
      );

      expect(out, isNot(contains('hunter2')));
      expect(out, isNot(contains('tok123')));
      expect(out, startsWith('password=***&'));
    });

    test('that is neither is redacted by key', () {
      for (final body in [
        '{"password": "hunter2", "pin": 8642, broken ${'x' * 200}',
        '{"note":"a", "token": "hunter2 and a tail that never clos',
        "data: {'refreshToken': 'hunter2'} ${'x' * 200}",
        'note: hi password=hunter2\nAuthorization: Bearer hunter2',
        'user[password]=hunter2&pad=${'x' * 200}',
      ]) {
        final out = format(body);
        expect(out, isNot(contains('hunter2')), reason: body);
        expect(out, isNot(contains('8642')), reason: body);
      }
    });

    test('keeps names that only contain a redacted key', () {
      expect(
        format('statusCode: 404, error_code=7'),
        'statusCode: 404, error_code=7',
      );
    });

    test('too large to redact is omitted', () {
      final out = format('password=hunter2&pad=${'x' * 300000}');

      expect(out, isNot(contains('hunter2')));
      expect(out, contains('omitted'));
      expect(out.length, lessThan(100));
    });
  });

  test('a short plain-text body is redacted by key too', () {
    expect(
      formatHttpBody('login failed, token: hunter2', const HttpLogPolicy()),
      'login failed, token: ***',
    );
  });

  test('logResponse does not throw on a body JSON cannot encode', () {
    final cyclic = <Object?>[];
    cyclic.add(cyclic);
    for (final body in <Object>[
      {'at': DateTime.utc(2026)},
      Object(),
      cyclic,
    ]) {
      HttpLogger.logResponse(
        HttpLogResponse(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/x'),
          statusCode: 200,
          duration: Duration.zero,
          body: body,
        ),
        policy: const HttpLogPolicy(bodies: HttpLogBodies.never),
      );
    }

    expect(captured, List.filled(3, '← 200 GET /x · 0ms'));
  });
}
