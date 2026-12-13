import 'package:offline_sync_kit/src/contract/json_read.dart';

/// A row as the server serialises it. Exists only at the handler edge: a
/// handler parses it into its own typed model.
typedef WireRow = Map<String, Object?>;

/// A delete delivered in `deleted[]`.
final class Tombstone {
  const Tombstone({required this.id, this.deletedAt});

  factory Tombstone.fromJson(Object? raw, String at) {
    final json = asObject(raw, at);
    final when = optional<String>(json, 'deleted_at', at);
    return Tombstone(
      id: idOf(json['id'], '$at.id'),
      deletedAt: when == null ? null : parseTime(when, '$at.deleted_at'),
    );
  }

  final Object id;
  final DateTime? deletedAt;
}

/// One page of `GET pull`.
final class PullPage {
  const PullPage({
    required this.entity,
    required this.changes,
    required this.deleted,
    required this.nextCursor,
    required this.hasMore,
    required this.serverTime,
    this.scopeRevision,
    this.total,
  });

  factory PullPage.fromJson(Map<String, Object?> json) {
    const at = 'pull';
    final changes = requiredList(json, 'changes', at);
    final deleted = requiredList(json, 'deleted', at);
    return PullPage(
      entity: required<String>(json, 'entity', at),
      changes: [
        for (var i = 0; i < changes.length; i++)
          asObject(changes[i], '$at.changes[$i]'),
      ],
      deleted: [
        for (var i = 0; i < deleted.length; i++)
          Tombstone.fromJson(deleted[i], '$at.deleted[$i]'),
      ],
      nextCursor: optional<String>(json, 'next_cursor', at),
      hasMore: required<bool>(json, 'has_more', at),
      serverTime: requiredTime(json, 'server_time', at),
      scopeRevision: optional<String>(json, 'scope_revision', at),
      total: optional<int>(json, 'total', at),
    );
  }

  final String entity;
  final List<WireRow> changes;
  final List<Tombstone> deleted;

  /// Opaque; stored and sent back byte for byte.
  final String? nextCursor;
  final bool hasMore;
  final DateTime serverTime;

  /// Only on the last page of a scoped dataset.
  final String? scopeRevision;

  /// Only when asked for with `with_total`.
  final int? total;

  List<Object> get deletedIds => [for (final t in deleted) t.id];
}
