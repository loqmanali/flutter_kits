import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

import 'support/fixture_transport.dart';

Map<String, Object?> dataOf(String name) {
  final body = Fixture.load(name).body! as Map<String, Object?>;
  return body['data']! as Map<String, Object?>;
}

void main() {
  test('bootstrap parses to the typed handshake', () {
    final h = SyncHandshake.fromJson(dataOf('bootstrap'));
    expect(h.contractVersion, 1);
    expect(h.serverTime, DateTime.utc(2026, 12, 1, 10, 5));
    expect(h.flags.offlineSyncEnabled, isTrue);
    expect(h.config.batchSize, 100);
    expect(h.config.pullBatchSize, 100);
    expect(h.config.pullMinIntervalSeconds, 30);
    expect(h.config.cursorTtlDays, 30);
    expect(h.enabledModules, ['notes']);
    expect(h.cursors, {'notes': 'djI6MDowOjA6MA'});
    final notes = h.datasets['notes']!;
    expect(notes.readable, isTrue);
    expect(notes.writable, isFalse);
    expect(notes.scoped, isTrue);
    expect(notes.schema, 'sha1:62608d5a37a3c2546bcc075b873c7ec764822969');
  });

  test('missing feature_flags means sync disabled', () {
    final data = {...dataOf('bootstrap')}..remove('feature_flags');
    expect(SyncHandshake.fromJson(data).flags.offlineSyncEnabled, isFalse);
  });

  test('pull_first_page', () {
    final p = PullPage.fromJson(dataOf('pull_first_page'));
    expect(p.entity, 'notes');
    expect(p.changes, hasLength(2));
    expect(p.changes.first, {
      'id': 1,
      'title': 'note 1',
      'row_version': '0',
      'updated_at': '2026-12-01T10:00:00.000000Z',
    });
    expect(p.deleted, isEmpty);
    expect(p.nextCursor, 'djI6MTc5NjExOTIwMToyOjA6MTc5NjExOTUwMA');
    expect(p.hasMore, isTrue);
    expect(p.scopeRevision, isNull);
    expect(p.serverTime, DateTime.utc(2026, 12, 1, 10, 5));
  });

  test('pull_last_page_scoped carries scope_revision', () {
    final p = PullPage.fromJson(dataOf('pull_last_page_scoped'));
    expect(p.hasMore, isFalse);
    expect(p.changes.single['id'], 3);
    expect(
      p.scopeRevision,
      '3bd482e70bc1c8b6b9b9965d50326c5dce3cb8cfb2a312baff1bd2b113caa0ab',
    );
  });

  test('pull_edit_row_version', () {
    final p = PullPage.fromJson(dataOf('pull_edit_row_version'));
    expect(p.changes.single['row_version'], '1');
    expect(p.changes.single['title'], 'note 2 edited');
  });

  test('pull_tombstone yields a typed tombstone', () {
    final p = PullPage.fromJson(dataOf('pull_tombstone'));
    expect(p.changes, isEmpty);
    expect(p.deleted.single.id, 3);
    expect(p.deleted.single.deletedAt, DateTime.utc(2026, 12, 1, 10, 10));
    expect(p.deletedIds, [3]);
  });

  test('pull_settle_resend repeats the cursor it was asked from', () {
    final p = PullPage.fromJson(dataOf('pull_settle_resend'));
    expect(p.changes.single['title'], 'fresh');
    expect(p.hasMore, isFalse);
  });

  test('revisions', () {
    final r = SyncRevisions.fromJson(dataOf('revisions'));
    expect(
      r.revisions['notes'],
      '3bd482e70bc1c8b6b9b9965d50326c5dce3cb8cfb2a312baff1bd2b113caa0ab',
    );
    expect(r.dataRevisions['notes'], 'v1:1796119202:3:0');
    expect(r.serverTime, DateTime.utc(2026, 12, 1, 10, 5));
  });

  test('scope', () {
    final s = ScopeManifest.fromJson(dataOf('scope'));
    expect(s.entity, 'notes');
    expect(s.ids, [1, 2, 3]);
    expect(s.count, 3);
    expect(
      s.scopeRevision,
      '3bd482e70bc1c8b6b9b9965d50326c5dce3cb8cfb2a312baff1bd2b113caa0ab',
    );
  });

  group('malformed answers raise SyncProtocolException', () {
    test('handshake without contract_version', () {
      final data = {...dataOf('bootstrap')}..remove('contract_version');
      expect(
        () => SyncHandshake.fromJson(data),
        throwsA(isA<SyncProtocolException>()),
      );
    });
    test('pull with changes of the wrong type', () {
      final data = {...dataOf('pull_first_page'), 'changes': 'nope'};
      expect(
        () => PullPage.fromJson(data),
        throwsA(isA<SyncProtocolException>()),
      );
    });
    test('pull with has_more missing', () {
      final data = {...dataOf('pull_first_page')}..remove('has_more');
      expect(
        () => PullPage.fromJson(data),
        throwsA(isA<SyncProtocolException>()),
      );
    });
    test('tombstone id of the wrong type', () {
      final data = {
        ...dataOf('pull_tombstone'),
        'deleted': [
          {'id': true},
        ],
      };
      expect(
        () => PullPage.fromJson(data),
        throwsA(isA<SyncProtocolException>()),
      );
    });
    test('server_time that is not a date', () {
      final data = {...dataOf('pull_first_page'), 'server_time': 'soon'};
      expect(
        () => PullPage.fromJson(data),
        throwsA(isA<SyncProtocolException>()),
      );
    });
  });

  test('closed sets: unknown wire value is null, never an exception', () {
    expect(SyncIdKind.tryParse('string'), SyncIdKind.string);
    expect(SyncIdKind.tryParse('uuid-v9'), isNull);
    expect(SyncIdKind.tryParse(null), isNull);
    expect(
      SyncErrorCode.tryParse('cursor_expired'),
      SyncErrorCode.cursorExpired,
    );
    expect(SyncErrorCode.tryParse('who_knows'), isNull);
  });
}
