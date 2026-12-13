import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:offline_sync_kit/src/drift/sync_sql.dart';
import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/scope_state.dart';
import 'package:offline_sync_kit/src/store/setting_keys.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';

/// A [SyncStore] on the kit's two tables inside the host's own Drift database
/// (`SyncMetadata`, `SyncSettings`; list them in your `@DriftDatabase`).
///
/// Raw SQL on purpose: the kit ships no generated code, so a consumer needs
/// no `build_runner` step for it. Because [db] is the host's database, rows a
/// `DatasetHandler` writes through the same [db] and the cursor commit in one
/// [transaction].
class DriftSyncStore implements SyncStore {
  DriftSyncStore(this.db, {this._clock = DateTime.now});

  final GeneratedDatabase db;
  final DateTime Function() _clock;

  @override
  Future<T> transaction<T>(Future<T> Function() body) => db.transaction(body);

  @override
  Future<String?> cursor(String wire) async =>
      (await _meta(wire))?.readNullable<String>(SyncSql.cursor);

  @override
  Future<void> setCursor(String wire, String? cursor) =>
      _write(wire, {SyncSql.cursor: cursor});

  @override
  Future<ScopeState?> scope(String wire) async {
    final row = await _meta(wire);
    final revision = row?.readNullable<String>(SyncSql.scopeRevision);
    if (row == null || revision == null) return null;
    final extra = await setting(SyncSettingKeys.scopeExtra(wire));
    return ScopeState(
      revision: revision,
      checkedAt: row.readNullable<DateTime>(SyncSql.scopeReconciledAt),
      extra: extra == null
          ? const {}
          : (jsonDecode(extra) as Map<String, Object?>),
    );
  }

  @override
  Future<void> setScope(String wire, ScopeState? state) =>
      transaction(() async {
        await _write(wire, {
          SyncSql.scopeRevision: state?.revision,
          SyncSql.scopeReconciledAt: state?.checkedAt,
        });
        final extra = state?.extra ?? const {};
        await setSetting(
          SyncSettingKeys.scopeExtra(wire),
          extra.isEmpty ? null : jsonEncode(extra),
        );
      });

  @override
  Future<String?> setting(String key) async {
    final rows = await db
        .customSelect(SyncSql.selectSetting, variables: [Variable(key)])
        .get();
    return rows.isEmpty ? null : rows.first.read<String>(SyncSql.value);
  }

  @override
  Future<void> setSetting(String key, String? value) async {
    if (value == null) {
      await db.customUpdate(
        SyncSql.deleteSetting,
        variables: [Variable(key)],
        updates: {},
      );
      return;
    }
    await _upsert(SyncSql.settings, SyncSql.key, {
      SyncSql.key: key,
      SyncSql.value: value,
      SyncSql.updatedAt: _clock(),
    });
  }

  @override
  Future<Completeness> completeness(String wire) async =>
      Completeness.tryParse(
        (await _meta(wire))?.readNullable<String>(SyncSql.cacheCompleteness),
      ) ??
      Completeness.partial;

  @override
  Future<DateTime?> lastSyncedAt(String wire) async =>
      (await _meta(wire))?.readNullable<DateTime>(SyncSql.lastSyncedAt);

  @override
  Future<void> markStarted(String wire, DateTime at) => _write(wire, {
    SyncSql.lastSyncStartedAt: at,
    SyncSql.lastSyncStatus: SyncMark.started.wire,
    SyncSql.lastError: null,
  });

  @override
  Future<void> markSyncedComplete(String wire, DateTime at) =>
      _synced(wire, at, Completeness.complete);

  @override
  Future<void> markSyncedIncomplete(String wire, DateTime at) =>
      _synced(wire, at, Completeness.partial);

  @override
  Future<void> markError(String wire, DateTime at, String message) =>
      _ended(wire, at, SyncMark.error, message);

  @override
  Future<void> markRejected(String wire, DateTime at, String message) =>
      _ended(wire, at, SyncMark.rejected, message);

  @override
  Future<void> markFailed(String wire, DateTime at, String message) =>
      _ended(wire, at, SyncMark.failed, message);

  @override
  Future<void> markPaused(String wire, DateTime at) => _ended(
    wire,
    at,
    SyncMark.paused,
    null,
    completeness: Completeness.partial,
  );

  @override
  Future<Set<String>> interrupted() async {
    final rows = await db
        .customSelect(
          SyncSql.selectInterrupted,
          variables: [Variable(SyncMark.started.wire)],
        )
        .get();
    return {for (final r in rows) r.read<String>(SyncSql.entityType)};
  }

  @override
  Future<void> invalidate(String wire, DateTime at) => transaction(() async {
    await _write(wire, {
      SyncSql.cursor: null,
      SyncSql.cacheCompleteness: Completeness.partial.wire,
      SyncSql.scopeRevision: null,
      SyncSql.scopeReconciledAt: null,
      SyncSql.lastSyncedAt: null,
      SyncSql.lastError: null,
    }, at: at);
    await setSetting(SyncSettingKeys.scopeExtra(wire), null);
  });

  Future<void> _synced(String wire, DateTime at, Completeness completeness) =>
      _write(wire, {
        SyncSql.lastSyncCompletedAt: at,
        SyncSql.lastSyncStatus: SyncMark.synced.wire,
        SyncSql.cacheCompleteness: completeness.wire,
        SyncSql.lastSyncedAt: at,
        SyncSql.lastError: null,
      }, at: at);

  Future<void> _ended(
    String wire,
    DateTime at,
    SyncMark mark,
    String? message, {
    Completeness? completeness,
  }) => _write(wire, {
    SyncSql.lastSyncCompletedAt: at,
    SyncSql.lastSyncStatus: mark.wire,
    SyncSql.lastError: message,
    if (completeness != null) SyncSql.cacheCompleteness: completeness.wire,
  }, at: at);

  Future<QueryRow?> _meta(String wire) async {
    final rows = await db
        .customSelect(SyncSql.selectMetadata, variables: [Variable(wire)])
        .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// Writes [columns] of [wire]'s row (creating it) and stamps `updated_at`.
  Future<void> _write(
    String wire,
    Map<String, Object?> columns, {
    DateTime? at,
  }) => _upsert(SyncSql.metadata, SyncSql.entityType, {
    SyncSql.entityType: wire,
    ...columns,
    SyncSql.updatedAt: at ?? _clock(),
  });

  Future<void> _upsert(
    String table,
    String keyColumn,
    Map<String, Object?> values,
  ) => db.customUpdate(
    SyncSql.upsert(table, keyColumn, values.keys),
    variables: [for (final v in values.values) Variable<Object>(v)],
    updates: {},
  );
}
