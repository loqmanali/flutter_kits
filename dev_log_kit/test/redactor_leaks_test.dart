// A secret sent through every road the log records must be neither in the
// store nor in the shared file.
import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/controller_rig.dart';
import 'support/helpers.dart';

/// Every secret below carries this marker; nothing with it may survive.
const marker = 'Zz9';

void main() {
  late ControllerRig rig;
  setUp(() => rig = ControllerRig());
  tearDown(() => rig.dispose());

  Future<String> stored() async {
    await rig.store.settled;
    return [for (final e in rig.store.snapshot()) LogText.entry(e)].join('\n');
  }

  Future<String> exported() async {
    await rig.pump();
    await rig.controller.export();
    return rig.sharer.shared.single.text;
  }

  Future<void> send(RequestOptions options, [Object? answer]) async {
    final adapter = rig.log.record(
      Scripted((_, _) => jsonBody(answer ?? {'ok': true})),
    );
    await drain(await adapter.fetch(options, null, null));
  }

  Future<void> check() async {
    final log = await stored();
    expect(log, isNot(contains(marker)));
    expect(await exported(), isNot(contains(marker)));
  }

  test('field names in nested JSON, both directions', () async {
    final body = {
      'data': {
        'newPin': 'Zz9a',
        'oldPin': 'Zz9b',
        'pinCode': 'Zz9c',
        'oldPwd': 'Zz9d',
        'passphrase': 'Zz9e',
        'emailOtp': 'Zz9f',
        'data.pin': 'Zz9g',
        'accessKey': 'Zz9h',
        'deviceTokens': ['Zz9i-opaque'],
        'refresh_tokens': ['Zz9j-opaque'],
        'fcmTokens': 'Zz9k-opaque',
      },
    };
    await send(req(method: 'POST', data: body), body);
    await check();
  });

  test('headers that carry a credential under another name', () async {
    await send(
      req(
        headers: {
          'Authentication': 'Zz9a',
          'X-Authorization': 'Zz9b',
          'Ocp-Apim-Subscription-Key': 'Zz9c',
          'X-Auth-Key': 'Zz9d',
          'X-Session-Key': 'Zz9e',
          'X-Auth': 'Zz9f',
          'X-Pin': 'Zz9g',
          'Cookie': 'Zz9h-bare; a=Zz9i',
        },
      ),
    );
    await check();
  });

  test('form-encoded text, with brackets and percent signs', () async {
    await send(
      req(
        method: 'POST',
        data:
            'user%5Bpassword%5D=Zz9a&user[pin]=Zz9b&d%5Btoken%5D=Zz9c'
            '&password=two+words+Zz9d&pin=Zz9e&code=Zz9f',
        headers: {'content-type': 'application/x-www-form-urlencoded'},
      ),
    );
    await check();
  });

  test('multipart fields with bracket names', () async {
    await send(
      req(
        method: 'POST',
        data: FormData.fromMap({'user[pin]': 'Zz9a', 'data.pin': 'Zz9b'}),
      ),
    );
    await check();
  });

  test('query strings: a short one-time code, a link inside a link', () async {
    await send(
      req(
        query: {
          'code': '930017',
          'redirect': 'https://api.example.com/cb?token=Zz9a',
        },
      ),
    );
    await check();
    expect(await stored(), isNot(contains('930017')));
  });

  test('secrets inside error messages and events', () async {
    final messages = [
      'Authorization: Token Zz9aaaaaaaa',
      'Authorization: Bearer Zz9',
      '{Authorization: Bearer Zz9abcdefgh, Accept: x}',
      'Cookie: theme=dark; sess=Zz9bbbbbbbb',
      'Set-Cookie: a=1; b=Zz9cccccccc',
      'pin=Zz9',
      'otp=Zz9',
      'bad user[password]=Zz9dddd',
    ];
    for (final m in messages) {
      rig.log.event(DevEventKind.info, m);
      rig.log.uncaught(StateError(m), null, context: m);
    }
    final adapter = rig.log.record(
      Scripted((_, _) => throw StateError(messages.join('\n'))),
    );
    await expectLater(adapter.fetch(req(), null, null), throwsStateError);
    await check();
  });

  test('a stray percent sign in a name does not throw', () {
    final s = redactor.scrubber();
    expect(s.text('100%zz=1&a%5Bpin%5D=Zz9'), isNot(contains(marker)));
  });

  test('operation names and token counts stay readable', () {
    final s = redactor.scrubber();
    const line = 'verifyOtp: ApiFailure OTP_INVALID, spin: 4';
    expect(s.text(line), line);
    final counts = {'total_tokens': 120, 'max_tokens': '100'};
    expect(s.json(counts, BodySide.response), counts);
  });

  test('the notes the host adds to the export header', () async {
    final noted = ControllerRig(notes: ['push token=Zz9a-push']);
    addTearDown(noted.dispose);
    await noted.controller.export();
    expect(noted.sharer.shared.single.text, isNot(contains(marker)));
  });
}
