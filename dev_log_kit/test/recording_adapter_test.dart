// The recorder at the bottom of Dio's pipeline: it must see everything and
// change nothing.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dev_log_kit/dev_log_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/helpers.dart';

void main() {
  group('hands the call on untouched', () {
    test(
      'the same response object, the same chunks, in the same order',
      () async {
        final chunks = [
          utf8.encode('{"items":'),
          utf8.encode('[1,2,3]'),
          utf8.encode('}'),
        ];
        final body = ResponseBody(
          Stream.fromIterable(chunks),
          200,
          statusMessage: 'OK',
          headers: jsonHeaders,
        );
        final rig = Rig(Scripted((_, _) => body));
        final got = await rig.adapter.fetch(req(), null, null);
        expect(identical(got, body), isTrue);
        final seen = <List<int>>[];
        await got.stream.forEach(seen.add);
        expect(seen, chunks);
        await rig.store.settled;
        expect(rig.call.phase, CallPhase.done);
        expect(rig.call.status, 200);
        expect(rig.call.responseBody!.kind, BodyKind.json);
      },
    );

    test('an HTTP error answer is recorded and still handed on', () async {
      final rig = Rig(
        Scripted((_, _) => jsonBody({'code': 'NOPE'}, status: 404)),
      );
      await rig.send(req());
      expect(rig.call.status, 404);
      expect(rig.call.isProblem, isTrue);
    });

    test('closing closes the adapter under it', () {
      final inner = Scripted((_, _) => jsonBody({}));
      Rig(inner).adapter.close(force: true);
      expect(inner.closedWith, isTrue);
    });
  });

  group('what it keeps of a request', () {
    test('headers masked, body pretty-printed without credentials', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      await rig.send(
        req(
          method: 'post',
          path: '/auth/login',
          data: {'phone': '+15550100000', 'password': 'S3cret!pass'},
          headers: {
            'Authorization': 'Bearer mock-access-17-1837462910',
            'X-Request-Id': 'rid-1',
          },
          query: {'lang': 'ar'},
          extra: {DevLogExtra.operation: 'login'},
        ),
      );
      final c = rig.call;
      expect(c.method, 'POST');
      expect(c.url, 'https://api.example.com/v1/auth/login?lang=ar');
      expect(c.operation, 'login');
      expect(c.requestId, 'rid-1');
      final auth = c.requestHeaders.firstWhere(
        (h) => h.name == 'Authorization',
      );
      expect(auth.value, isNot(contains('1837462910')));
      expect(c.requestBody!.text, contains('"phone": "+15550100000"'));
      expect(c.requestBody!.text, isNot(contains('S3cret!pass')));
      // Raw values for the reveal switch.
      expect(
        rig.store.secretsOf(c.id).values,
        containsAll(['S3cret!pass', 'mock-access-17-1837462910']),
      );
    });

    test('a multipart file shows extension and size, never its name', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      await rig.send(
        req(
          method: 'POST',
          data: FormData.fromMap({
            'note': 'hello',
            'password': 'pw-in-form',
            'file': MultipartFile.fromBytes(
              List<int>.filled(1234, 1),
              filename: 'Test User - private notes.PDF',
              contentType: DioMediaType('application', 'pdf'),
            ),
          }),
        ),
      );
      final body = rig.call.requestBody!;
      expect(body.kind, BodyKind.form);
      expect(body.text, contains('note: hello'));
      expect(body.text, contains('file (.PDF, application/pdf, 1234 bytes)'));
      expect(body.text, isNot(contains('Tester')));
      expect(body.text, isNot(contains('pw-in-form')));
    });

    test('a List<int>, bytes and a stream are bytes, not JSON', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      await rig.send(req(method: 'POST', data: <int>[1, 2, 3, 4]));
      await rig.send(req(method: 'POST', data: Uint8List(10)));
      await rig.send(
        req(method: 'POST', data: const Stream<List<int>>.empty()),
      );
      final bodies = rig.calls.map((c) => c.requestBody!).toList();
      expect(bodies.map((b) => b.kind), everyElement(BodyKind.binary));
      expect(bodies.map((b) => b.bytes), [4, 10, -1]);
      expect(bodies.map((b) => b.text), everyElement(isEmpty));
    });

    test('a request body is capped like a response', () async {
      final rig = Rig(
        Scripted((_, _) => jsonBody({})),
        maxParseBytes: 1000,
        maxBodyChars: 200,
      );
      await rig.send(
        req(method: 'POST', data: 'password=hunter22&${'x' * 5000}'),
      );
      final body = rig.call.requestBody!;
      expect(body.truncated, isTrue);
      expect(body.text.length, lessThanOrEqualTo(200));
      expect(body.text, isNot(contains('hunter22')));
      expect(body.bytes, greaterThan(5000));
    });

    test('a JSON string is read as JSON, any other string as text', () async {
      final rig = Rig(Scripted((_, _) => jsonBody({})));
      await rig.send(req(method: 'POST', data: '{"password":"pw1"}'));
      await rig.send(
        req(method: 'POST', data: 'grant=x&client_secret=abcdefgh1234'),
      );
      expect(rig.calls[0].requestBody!.kind, BodyKind.json);
      expect(rig.calls[1].requestBody!.kind, BodyKind.text);
      expect(rig.calls[1].requestBody!.text, isNot(contains('abcdefgh1234')));
    });
  });

  group('what it keeps of an answer', () {
    test('sizes are bytes, not characters', () async {
      final text = 'é' * 100;
      final rig = Rig(
        Scripted(
          (_, _) => ResponseBody(
            Stream.value(utf8.encode(text)),
            200,
            headers: {
              Headers.contentTypeHeader: ['text/plain'],
            },
          ),
        ),
        maxBodyChars: 50,
      );
      await rig.send(req());
      final body = rig.call.responseBody!;
      expect(body.bytes, 200);
      expect(body.text.length, 50);
      expect(body.shownBytes, 100);
      expect(body.truncated, isTrue);
      expect(LogText.bodyFacts(body), contains('first 100 B shown'));
    });

    test('the content type charset decides how bytes are read', () async {
      final rig = Rig(
        Scripted(
          (_, _) => ResponseBody(
            Stream.value(latin1.encode('café')),
            200,
            headers: {
              Headers.contentTypeHeader: ['text/plain; charset=ISO-8859-1'],
            },
          ),
        ),
      );
      await rig.send(req());
      expect(rig.call.responseBody!.text, 'café');
    });

    test('no body, an image, and JSON without a content type', () async {
      final rig = Rig(
        Scripted((o, _) {
          return switch (o.path) {
            '/none' => ResponseBody(const Stream.empty(), 204),
            '/img' => ResponseBody(
              Stream.value(Uint8List(2048)),
              200,
              headers: {
                Headers.contentTypeHeader: ['image/png'],
              },
            ),
            _ => ResponseBody(Stream.value(utf8.encode('{"a":1}')), 200),
          };
        }),
      );
      await rig.send(req(path: '/none'));
      await rig.send(req(path: '/img'));
      await rig.send(req(path: '/guess'));
      expect(rig.calls[0].responseBody, isNull);
      expect(rig.calls[1].responseBody!.kind, BodyKind.binary);
      expect(rig.calls[1].responseBody!.bytes, 2048);
      expect(rig.calls[2].responseBody!.kind, BodyKind.json);
    });

    test(
      'a token in an answer is masked in the log, intact for the caller',
      () async {
        final rig = Rig(
          Scripted(
            (_, _) => jsonBody({
              'accessToken': 'mock-access-3-99120044',
              'name': 'Tester',
            }),
          ),
        );
        final bytes = await rig.send(req());
        expect(utf8.decode(bytes), contains('99120044'));
        expect(rig.call.responseBody!.text, isNot(contains('99120044')));
        expect(rig.call.responseBody!.text, contains('Tester'));
      },
    );

    test('a 1 MB body: the reader is never held up by the log', () async {
      final big = jsonEncode({
        'items': [
          for (var i = 0; i < 20000; i++)
            {'id': i, 'name': 'item $i', 'note': 'x' * 20},
        ],
      });
      expect(big.length, greaterThan(1000000));
      final inner = Scripted(
        (_, _) => ResponseBody(
          Stream.fromIterable([
            for (var i = 0; i < big.length; i += 16384)
              utf8.encode(
                big.substring(
                  i,
                  i + 16384 > big.length ? big.length : i + 16384,
                ),
              ),
          ]),
          200,
          headers: jsonHeaders,
        ),
      );
      final rig = Rig(inner, maxParseBytes: 2 * 1024 * 1024);
      final bytes = await drain(await rig.adapter.fetch(req(), null, null));
      expect(utf8.decode(bytes), big);
      // The call is finished for the app; the body is still being worked on
      // somewhere else.
      expect(rig.call.phase, CallPhase.done);
      expect(rig.call.responseBody, isNull);
      await rig.store.settled;
      final body = rig.call.responseBody!;
      expect(body.kind, BodyKind.json);
      expect(body.truncated, isTrue);
      expect(body.text.length, lessThanOrEqualTo(128 * 1024));
      expect(body.bytes, utf8.encode(big).length);
    });

    test('a body larger than the reading limit: all of it goes on, the first part is kept', () async {
      final rig = Rig(
        Scripted(
          (_, _) => ResponseBody(
            Stream.fromIterable([
              utf8.encode('a' * 600),
              utf8.encode('b' * 600),
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: ['text/plain'],
            },
          ),
        ),
        maxParseBytes: 1000,
      );
      final bytes = await rig.send(req());
      expect(bytes.length, 1200);
      expect(rig.call.responseBody!.bytes, 1200);
      expect(rig.call.responseBody!.truncated, isTrue);
    });
  });
}
