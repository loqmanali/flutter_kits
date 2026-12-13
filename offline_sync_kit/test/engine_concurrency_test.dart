import 'dart:async';

import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fake_handlers.dart';
import 'support/fixture_transport.dart';

/// Holds every pull until the test answers it.
class _HeldPulls implements SyncTransport {
  final pulls = <Completer<SyncHttpResponse>>[];

  @override
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  }) async {
    if (path == 'bootstrap') {
      final handshake = Exchange.handshake();
      return SyncHttpResponse(handshake.status, handshake.body);
    }
    if (path == 'revisions') return const SyncHttpResponse(404, null);
    final held = Completer<SyncHttpResponse>();
    pulls.add(held);
    return held.future;
  }

  Future<void> answer(int index, Exchange page) async {
    pulls[index].complete(SyncHttpResponse(page.status, page.body));
    await pumpEventQueue();
  }
}

Exchange _page(String next, {List<int> rows = const [], bool more = false}) =>
    Exchange.page(
      'notes',
      changes: [
        for (final id in rows) {'id': id},
      ],
      next: next,
      hasMore: more,
    );

void main() {
  late _HeldPulls transport;
  late FakeHandler notes;
  late SyncEngine engine;

  setUp(() {
    transport = _HeldPulls();
    notes = FakeHandler();
    engine = SyncEngine(
      client: SyncClient(transport),
      store: InMemorySyncStore(),
      datasets: [DatasetSpec('notes', notes)],
    );
  });

  test('a second sync() waits for the running one', () async {
    final first = engine.sync();
    await pumpEventQueue();
    final second = engine.sync();
    await pumpEventQueue();
    // Two passes in flight can apply an older page over a newer tombstone and
    // keep the newer cursor, so the deleted row would stay for good.
    expect(transport.pulls, hasLength(1));

    await transport.answer(0, _page('a', rows: [1]));
    await first;
    await pumpEventQueue();
    expect(transport.pulls, hasLength(2));
    await transport.answer(1, _page('b'));
    await second;
  });

  test('cancel() also stops a sync that is still waiting', () async {
    final first = engine.sync();
    await pumpEventQueue();
    final second = engine.sync();
    engine.cancel();
    await transport.answer(0, _page('a', rows: [1], more: true));

    expect((await first).status, SyncRunStatus.cancelled);
    expect((await second).status, SyncRunStatus.cancelled);
    expect(transport.pulls, hasLength(1));
  });

  test('a failed sync does not block the next', () async {
    final first = engine.sync();
    final refused = expectLater(first, throwsA(isA<SyncProtocolException>()));
    await pumpEventQueue();
    final second = engine.sync();
    transport.pulls[0].complete(const SyncHttpResponse(500, null));
    await refused;
    await pumpEventQueue();
    await transport.answer(1, _page('b'));
    expect((await second).status, SyncRunStatus.completed);
  });
}
