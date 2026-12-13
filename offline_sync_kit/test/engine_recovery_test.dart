import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';

const afterPage1 = 'djI6MTc5NjExOTIwMToyOjA6MTc5NjExOTUwMA';
const afterPage2 = 'djI6MTc5NjExOTIwMjozOjA6MTc5NjExOTUwMA';
const resetCursor = 'djI6MToxOjA6MTc5NTk5NjgwMA';
const expiredCursor = 'djI6MToxOjA6MTc5MDgxMjgwMA';

void main() {
  late InMemorySyncStore store;
  late FakeHandler notes;
  late FakeHandler tags;

  setUp(() {
    store = InMemorySyncStore();
    notes = FakeHandler();
    tags = FakeHandler();
  });

  SyncEngine engineOver(
    FixtureTransport transport, {
    bool Function()? isOnline,
  }) => SyncEngine(
    client: SyncClient(transport),
    store: store,
    datasets: [DatasetSpec('notes', notes), DatasetSpec('tags', tags)],
    env: SyncEnvironment(
      clock: () => DateTime.utc(2026, 12, 1, 10),
      isOnline: isOnline ?? () => true,
    ),
  );

  group('409 reset', () {
    test(
      'clears the cursor and the handler, then restarts from null',
      () async {
        await store.setCursor('notes', resetCursor);
        notes.rows[99] = {'id': 99, 'title': 'stale'};
        final transport = FixtureTransport([
          Exchange.handshake(),
          Exchange.fixture('err_409_reset', limit: 2),
          // restart: NO cursor in the request
          Exchange.fixture('pull_first_page'),
          Exchange.fixture('pull_last_page_scoped'),
        ], noRevisions: true);
        await engineOver(transport).sync(only: {'notes'});
        expect(transport.drained, isTrue);
        expect(notes.resets, 1);
        expect(notes.rows.keys, [1, 2, 3]);
        expect(await store.cursor('notes'), afterPage2);
      },
    );

    test('a second reset in one run surfaces', () async {
      await store.setCursor('notes', resetCursor);
      // the retry carries no cursor, so script that request by hand
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('err_409_reset', limit: 2),
        Exchange(
          'pull',
          const {'entity': 'notes', 'limit': '2'},
          409,
          Fixture.load('err_409_reset').body,
        ),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(only: {'notes'}),
        throwsA(isA<SyncCursorReset>()),
      );
    });
  });

  group('422 expired cursor', () {
    test('restarts from null once and completes', () async {
      await store.setCursor('notes', expiredCursor);
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('err_422_expired', limit: 2),
        Exchange.fixture('pull_first_page'),
        Exchange.fixture('pull_last_page_scoped'),
      ], noRevisions: true);
      await engineOver(transport).sync(only: {'notes'});
      expect(transport.drained, isTrue);
      expect(notes.resets, 0, reason: 'expiry does not wipe rows');
      expect(await store.cursor('notes'), afterPage2);
    });

    test('a second failure surfaces', () async {
      await store.setCursor('notes', expiredCursor);
      final expired = Fixture.load('err_422_expired').body;
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('err_422_expired', limit: 2),
        Exchange('pull', const {'entity': 'notes', 'limit': '2'}, 422, expired),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(only: {'notes'}),
        throwsA(isA<SyncCursorExpired>()),
      );
    });

    test('a failure after the restart pages surfaces too', () async {
      await store.setCursor('notes', expiredCursor);
      final expired = Fixture.load('err_422_expired').body;
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('err_422_expired', limit: 2),
        Exchange.fixture('pull_first_page'),
        Exchange(
          'pull',
          const {'entity': 'notes', 'limit': '2', 'cursor': afterPage1},
          422,
          expired,
        ),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(only: {'notes'}),
        throwsA(isA<SyncCursorExpired>()),
      );
    });
  });

  group('errors that stop the whole run', () {
    final table = <String, Matcher>{
      'err_426': isA<SyncContractUnsupported>(),
      'err_423': isA<SyncDisabled>(),
      'err_403': isA<SyncForbidden>(),
    };
    for (final name in table.keys) {
      test(
        '$name on the first dataset: no second dataset is touched',
        () async {
          final transport = FixtureTransport([
            Exchange.handshake(extra: ['tags']),
            Exchange.fixture(name, limit: 2),
          ], noRevisions: true);
          await expectLater(engineOver(transport).sync(), throwsA(table[name]));
          expect(transport.requests, hasLength(2));
        },
      );
    }

    test('401 stops the run', () async {
      final transport = FixtureTransport([
        Exchange.handshake(extra: ['tags']),
        const Exchange(
          'pull',
          {'entity': 'notes', 'limit': '2'},
          401,
          {'success': false},
        ),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(),
        throwsA(isA<SyncUnauthorized>()),
      );
      expect(transport.requests, hasLength(2));
    });

    test('426 on the handshake stops before any pull', () async {
      final transport = FixtureTransport([
        const Exchange('bootstrap', {}, 426, {
          'success': false,
          'errors': {'code': 'unsupported_contract'},
        }),
      ], noRevisions: true);
      await expectLater(
        engineOver(transport).sync(),
        throwsA(isA<SyncContractUnsupported>()),
      );
    });
  });

  test('kill switch off: SyncDisabled before any pull', () async {
    final transport = FixtureTransport([Exchange.handshake(enabled: false)]);
    await expectLater(
      engineOver(transport).sync(),
      throwsA(isA<SyncDisabled>()),
    );
    expect(transport.requests, hasLength(1));
  });

  test(
    'unregistered and unreadable datasets are ignored and reported',
    () async {
      final transport = FixtureTransport([
        Exchange.handshake(extra: ['ghosts']),
        Exchange.fixture('pull_first_page'),
        Exchange.fixture('pull_last_page_scoped'),
      ], noRevisions: true);
      final outcome = await engineOver(transport)
          .sync(only: {'notes', 'ghosts'});
      expect(outcome.unregistered, ['ghosts']);
      expect(outcome.rowsApplied.keys, ['notes']);
      expect(tags.applyCalls, 0, reason: 'registered but not in the handshake');
      expect(transport.drained, isTrue);
    },
  );

  test(
    'cancel stops between pages with the cursor of the applied page',
    () async {
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('pull_first_page'),
        Exchange.fixture('pull_last_page_scoped'),
      ], noRevisions: true);
      final engine = engineOver(transport);
      notes.onApply = engine.cancel;
      final outcome = await engine.sync(only: {'notes'});
      expect(outcome.status, SyncRunStatus.cancelled);
      expect(transport.requests, hasLength(2));
      expect(await store.cursor('notes'), afterPage1);
      expect(store.lastMark('notes'), SyncMark.paused);
      expect(notes.rows.keys, [1, 2]);
    },
  );

  group('offline', () {
    test('no answer to the handshake', () async {
      final transport = FixtureTransport([Exchange.offline]);
      final outcome = await engineOver(transport).sync();
      expect(outcome.status, SyncRunStatus.offline);
    });

    test('no answer mid-pull marks the dataset failed', () async {
      final transport = FixtureTransport([
        Exchange.handshake(),
        Exchange.fixture('pull_first_page'),
        Exchange.offline,
      ], noRevisions: true);
      final outcome = await engineOver(transport).sync(only: {'notes'});
      expect(outcome.status, SyncRunStatus.offline);
      expect(store.lastMark('notes'), SyncMark.failed);
      expect(await store.cursor('notes'), afterPage1);
    });

    test('isOnline false: no request is made', () async {
      final transport = FixtureTransport(const []);
      final outcome = await engineOver(transport, isOnline: () => false).sync();
      expect(outcome.status, SyncRunStatus.offline);
      expect(transport.requests, isEmpty);
    });
  });
}
