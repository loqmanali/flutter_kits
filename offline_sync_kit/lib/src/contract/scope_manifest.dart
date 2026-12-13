import 'package:offline_sync_kit/src/contract/json_read.dart';
import 'package:offline_sync_kit/src/contract/sync_id_kind.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';

/// `GET scope?entity=`: every id this user may hold.
final class ScopeManifest {
  const ScopeManifest({
    required this.entity,
    required this.scopeRevision,
    required this.ids,
    required this.count,
    required this.serverTime,
    this.extra = const {},
  });

  factory ScopeManifest.fromJson(Map<String, Object?> json) {
    const at = 'scope';
    final ids = requiredList(json, 'ids', at);
    final count = required<int>(json, 'count', at);
    // A truncated list would purge every row it left out.
    if (count != ids.length) {
      throw SyncProtocolException('$at: count $count, ${ids.length} ids');
    }
    return ScopeManifest(
      entity: required<String>(json, 'entity', at),
      scopeRevision: required<String>(json, 'scope_revision', at),
      ids: [for (var i = 0; i < ids.length; i++) idOf(ids[i], '$at.ids[$i]')],
      count: count,
      serverTime: requiredTime(json, 'server_time', at),
      extra: {
        for (final e in json.entries)
          if (!_known.contains(e.key)) e.key: e.value,
      },
    );
  }

  static const _known = {
    'entity',
    'scope_revision',
    'ids',
    'count',
    'server_time',
  };

  final String entity;
  final String scopeRevision;
  final List<Object> ids;
  final int count;
  final DateTime serverTime;

  /// Every other key the server sent. Opaque: kept for the host's handler.
  final Map<String, Object?> extra;

  /// [ids] as the set a handler of [kind] compares against. Integer datasets
  /// accept integers only; string datasets take every id as its text.
  Set<Object> idSet(SyncIdKind kind) => switch (kind) {
    SyncIdKind.integer => {
      for (final id in ids)
        id is int
            ? id
            : throw SyncProtocolException(
                'scope.ids: $entity has integer ids, got $id',
              ),
    },
    SyncIdKind.string => {for (final id in ids) '$id'},
  };
}
