import 'dart:convert';
import 'dart:io';

import 'package:offline_sync_kit/offline_sync_kit.dart';
import 'package:test/test.dart';

/// Decoded golden file: `{request: {...}, response: {status, body}}`.
class Fixture {
  Fixture._(this.name, this.path, this.query, this.status, this.body);

  factory Fixture.load(String name) {
    final raw = jsonDecode(
      File('test/fixtures/$name.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final request = raw['request']! as Map<String, Object?>;
    final response = raw['response']! as Map<String, Object?>;
    return Fixture._(
      name,
      request['path']! as String,
      (request['query']! as Map<String, Object?>).map(
        (k, v) => MapEntry(k, '$v'),
      ),
      response['status']! as int,
      response['body'],
    );
  }

  final String name;
  final String path;
  final Map<String, String> query;
  final int status;
  final Object? body;
}

/// One scripted answer. Every exchange is matched against the request the
/// code under test actually sends: a client that builds a request different
/// from the fixture's `request` block fails the test.
class Exchange {
  const Exchange(this.path, this.query, this.status, this.body);

  /// [limit] adds the `limit` query the engine sends (its page size); the
  /// golden request blocks were recorded with their own.
  factory Exchange.fixture(String name, {int? limit}) {
    final f = Fixture.load(name);
    return Exchange(
      f.path,
      {...f.query, if (limit != null) 'limit': '$limit'},
      f.status,
      f.body,
    );
  }

  /// A fixture's request and status with a different body.
  factory Exchange.fixtureWith(
    String name,
    Object? Function(Object?) edit, {
    int? limit,
  }) {
    final f = Fixture.load(name);
    return Exchange(
      f.path,
      {...f.query, if (limit != null) 'limit': '$limit'},
      f.status,
      edit(f.body),
    );
  }

  /// The golden handshake with page size [pageSize], the kill switch set to
  /// [enabled], and [extra] datasets added (each readable, unscoped).
  ///
  /// [notesScoped] is false unless asked for (the golden file says true), so
  /// a test about paging need not script a scope manifest. [notesSchema]
  /// replaces notes' schema token; [scopedExtra] adds scoped datasets.
  factory Exchange.handshake({
    int pageSize = 2,
    bool enabled = true,
    List<String> extra = const [],
    List<String> scopedExtra = const [],
    bool notesReadable = true,
    bool notesScoped = false,
    String? notesSchema,
  }) => Exchange.fixtureWith('bootstrap', (body) {
    final data =
        (body! as Map<String, Object?>)['data']! as Map<String, Object?>;
    (data['sync_config']! as Map<String, Object?>)['pull_batch_size'] =
        pageSize;
    (data['feature_flags']! as Map<String, Object?>)['offline_sync_enabled'] =
        enabled;
    final datasets = data['datasets']! as Map<String, Object?>;
    final notes = datasets['notes']! as Map<String, Object?>;
    notes['readable'] = notesReadable;
    notes['scoped'] = notesScoped;
    if (notesSchema != null) notes['schema'] = notesSchema;
    for (final wire in [...extra, ...scopedExtra]) {
      datasets[wire] = {
        'readable': true,
        'writable': false,
        'scoped': scopedExtra.contains(wire),
        'schema': 'sha1:$wire',
      };
    }
    return body;
  });

  /// `GET scope?entity=[wire]` answering [ids] (the golden file's request and
  /// shape). [extra] adds the host's own top-level keys.
  factory Exchange.scope(
    String wire,
    List<Object> ids, {
    String? revision,
    Map<String, Object?> extra = const {},
  }) {
    final f = Fixture.load('scope');
    final body = jsonDecode(jsonEncode(f.body)) as Map<String, Object?>;
    final data = body['data']! as Map<String, Object?>;
    data
      ..['entity'] = wire
      ..['ids'] = ids
      ..['count'] = ids.length
      ..addAll(extra);
    if (revision != null) data['scope_revision'] = revision;
    return Exchange(f.path, {...f.query, 'entity': wire}, f.status, body);
  }

  /// `GET revisions` for [wires] answering [data] (wire -> data revision) and
  /// [scope] (wire -> scope revision); the golden file's request and shape.
  factory Exchange.revisions(
    List<String> wires, {
    Map<String, String> data = const {},
    Map<String, String> scope = const {},
  }) {
    final f = Fixture.load('revisions');
    final body = jsonDecode(jsonEncode(f.body)) as Map<String, Object?>;
    (body['data']! as Map<String, Object?>)
      ..['revisions'] = scope
      ..['data_revisions'] = data;
    return Exchange(
      f.path,
      {...f.query, 'entities': wires.join(',')},
      f.status,
      body,
    );
  }

  /// One pull page of [wire] with the engine's page size 2.
  factory Exchange.page(
    String wire, {
    String? cursor,
    List<Map<String, Object?>> changes = const [],
    String? next,
    bool hasMore = false,
    String? scopeRevision,
  }) => Exchange(
    'pull',
    {'entity': wire, 'limit': '2', 'cursor': ?cursor},
    200,
    {
      'success': true,
      'data': {
        'entity': wire,
        'changes': changes,
        'deleted': <Object?>[],
        'next_cursor': next,
        'has_more': hasMore,
        'server_time': '2026-12-01T10:05:00.000000Z',
        'scope_revision': ?scopeRevision,
      },
    },
  );

  /// A server that has no `revisions` endpoint.
  factory Exchange.noRevisionsEndpoint(List<String> wires) => Exchange(
    'revisions',
    {'data': '1', 'entities': wires.join(',')},
    404,
    {'success': false, 'message': 'Not Found'},
  );

  /// The transport found no answer at all.
  static const Exchange offline = Exchange('', {}, -1, null);

  final String path;
  final Map<String, String> query;
  final int status;
  final Object? body;
}

/// Serves [Exchange]s in order and fails the test on any request that does not
/// match the next one (path and query; headers belong to the real transport).
class FixtureTransport implements SyncTransport {
  /// [noRevisions] answers every `revisions` request with a 404 without
  /// using up the script: for tests that are not about revisions.
  FixtureTransport(Iterable<Exchange> script, {this.noRevisions = false})
    : _script = [...script];

  final bool noRevisions;

  final List<Exchange> _script;
  final List<String> requests = [];

  bool get drained => _script.isEmpty;

  @override
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  }) async {
    final sent = query.map((k, v) => MapEntry(k, '$v'));
    if (noRevisions && path == 'revisions') {
      return const SyncHttpResponse(404, {'success': false});
    }
    requests.add('$path $sent');
    if (_script.isEmpty) {
      fail('unexpected request $path $sent (script is empty)');
    }
    final next = _script.removeAt(0);
    if (next.status == -1) throw const SyncOfflineException('no answer');
    expect(path, next.path, reason: 'request path differs from the fixture');
    expect(sent, next.query, reason: 'request query differs from the fixture');
    return SyncHttpResponse(next.status, next.body);
  }
}
