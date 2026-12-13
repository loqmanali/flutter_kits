import 'package:drift/drift.dart';

/// Per-dataset sync state, one row per dataset `wire`.
///
/// It holds the cursor, the last-sync marks, `cache_completeness`
/// (partial/complete), the scope revision and when it was reconciled, and
/// `last_synced_at` (the freshness clock). A server's extra scope keys get no
/// columns: they are kept opaque (settings `scope_extra.<wire>`).
class SyncMetadata extends Table {
  TextColumn get entityType => text()();
  TextColumn get cursor => text().nullable()();
  DateTimeColumn get lastSyncStartedAt => dateTime().nullable()();
  DateTimeColumn get lastSyncCompletedAt => dateTime().nullable()();
  TextColumn get lastSyncStatus => text().nullable()();
  TextColumn get cacheCompleteness => text().nullable()();
  TextColumn get scopeRevision => text().nullable()();
  DateTimeColumn get scopeReconciledAt => dateTime().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {entityType};
}

/// Key/value sync state that is not per-dataset cursor metadata: schema
/// tokens, data revisions, scope extras.
class SyncSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
