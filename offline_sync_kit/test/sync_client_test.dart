import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fixture_transport.dart';

SyncClient clientFor(List<Exchange> script) =>
    SyncClient(FixtureTransport(script));

void main() {
  test(
    'every request is built exactly like the fixture request block',
    () async {
      final transport = FixtureTransport([
        Exchange.fixture('bootstrap'),
        Exchange.fixture('pull_first_page'),
        Exchange.fixture('pull_last_page_scoped'),
        Exchange.fixture('pull_edit_row_version'),
        Exchange.fixture('pull_tombstone'),
        Exchange.fixture('pull_settle_resend'),
        Exchange.fixture('revisions'),
        Exchange.fixture('scope'),
      ]);
      final client = SyncClient(transport);
      await client.bootstrap();
      await client.pull('notes', limit: 2);
      await client.pull(
        'notes',
        limit: 2,
        cursor: 'djI6MTc5NjExOTIwMToyOjA6MTc5NjExOTUwMA',
      );
      await client.pull(
        'notes',
        cursor: 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA',
      );
      await client.pull(
        'notes',
        cursor: 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA',
      );
      await client.pull(
        'notes',
        cursor: 'djI6MTc5NjExOTExMDowOjA6MTc5NjExOTIzMA',
      );
      final revisions = await client.revisions(['notes']);
      final scope = await client.scope('notes');
      expect(transport.drained, isTrue);
      expect(revisions.dataRevisions, isNotEmpty);
      expect(scope.ids, [1, 2, 3]);
    },
  );

  test('the request mismatch guard really fails', () async {
    final client = clientFor([Exchange.fixture('pull_first_page')]);
    await expectLater(
      client.pull('notes', limit: 3),
      throwsA(isA<TestFailure>()),
    );
  });

  final cases = <String, Matcher>{
    'err_426': isA<SyncContractUnsupported>(),
    'err_423': isA<SyncDisabled>(),
    'err_403': isA<SyncForbidden>(),
    'err_422_expired': isA<SyncCursorExpired>(),
    'err_409_reset': isA<SyncCursorReset>().having(
      (e) => e.resetAt,
      'resetAt',
      1796040000,
    ),
  };
  cases.forEach((name, matcher) {
    test('$name maps to its typed exception', () async {
      final f = Fixture.load(name);
      final client = clientFor([Exchange.fixture(name)]);
      await expectLater(
        client.pull('notes', cursor: f.query['cursor']),
        throwsA(matcher),
      );
    });
  });

  test('401 maps to SyncUnauthorized', () async {
    final client = clientFor([
      const Exchange('pull', {'entity': 'notes'}, 401, {'success': false}),
    ]);
    await expectLater(client.pull('notes'), throwsA(isA<SyncUnauthorized>()));
  });

  test('a non-JSON 502 and a success:false 200 are protocol errors', () async {
    final a = clientFor([
      const Exchange('pull', {'entity': 'notes'}, 502, '<html>bad gateway'),
    ]);
    await expectLater(a.pull('notes'), throwsA(isA<SyncProtocolException>()));
    final b = clientFor([
      const Exchange('pull', {'entity': 'notes'}, 200, {'success': false}),
    ]);
    await expectLater(b.pull('notes'), throwsA(isA<SyncProtocolException>()));
  });

  test('no answer surfaces as SyncOfflineException', () async {
    final client = clientFor([Exchange.offline]);
    await expectLater(
      client.pull('notes'),
      throwsA(isA<SyncOfflineException>()),
    );
  });

  test('exhaustive switch over the sealed hierarchy compiles', () {
    String label(SyncException e) => switch (e) {
      SyncContractUnsupported() => '426',
      SyncDisabled() => '423',
      SyncForbidden() => '403',
      SyncUnauthorized() => '401',
      SyncCursorExpired() => '422',
      SyncCursorReset() => '409',
      SyncOfflineException() => 'offline',
      SyncProtocolException() => 'protocol',
    };
    expect(label(const SyncDisabled('x')), '423');
  });
}
