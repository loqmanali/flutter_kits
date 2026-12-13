/// Every table, column and status name the raw SQL of [DriftSyncStore] uses,
/// in one place. Names are Drift's snake_case of `sync_tables.dart`.
abstract final class SyncSql {
  static const metadata = 'sync_metadata';
  static const settings = 'sync_settings';

  static const entityType = 'entity_type';
  static const cursor = 'cursor';
  static const lastSyncStartedAt = 'last_sync_started_at';
  static const lastSyncCompletedAt = 'last_sync_completed_at';
  static const lastSyncStatus = 'last_sync_status';
  static const cacheCompleteness = 'cache_completeness';
  static const scopeRevision = 'scope_revision';
  static const scopeReconciledAt = 'scope_reconciled_at';
  static const lastSyncedAt = 'last_synced_at';
  static const lastError = 'last_error';
  static const updatedAt = 'updated_at';

  static const key = 'key';
  static const value = 'value';

  /// `INSERT ... ON CONFLICT DO UPDATE` over [table] keyed by [keyColumn]:
  /// writes exactly the columns in [columns] (the key column is one of them).
  static String upsert(
    String table,
    String keyColumn,
    Iterable<String> columns,
  ) {
    final names = columns.toList();
    final marks = List.filled(names.length, '?').join(', ');
    final sets = [
      for (final c in names)
        if (c != keyColumn) '$c = excluded.$c',
    ].join(', ');
    return 'INSERT INTO $table (${names.join(', ')}) VALUES ($marks) '
        'ON CONFLICT($keyColumn) DO UPDATE SET $sets';
  }

  static const selectMetadata = 'SELECT * FROM $metadata WHERE $entityType = ?';
  static const selectSetting = 'SELECT $value FROM $settings WHERE $key = ?';
  static const deleteSetting = 'DELETE FROM $settings WHERE $key = ?';
  static const selectInterrupted =
      'SELECT $entityType FROM $metadata WHERE $lastSyncStatus = ?';

  /// Idempotent DDL, equal to what Drift generates for `sync_tables.dart`
  /// (a test compares the two with `PRAGMA table_info`).
  static const createMetadata =
      'CREATE TABLE IF NOT EXISTS $metadata ('
      '$entityType TEXT NOT NULL, '
      '$cursor TEXT NULL, '
      '$lastSyncStartedAt INTEGER NULL, '
      '$lastSyncCompletedAt INTEGER NULL, '
      '$lastSyncStatus TEXT NULL, '
      '$cacheCompleteness TEXT NULL, '
      '$scopeRevision TEXT NULL, '
      '$scopeReconciledAt INTEGER NULL, '
      '$lastSyncedAt INTEGER NULL, '
      '$lastError TEXT NULL, '
      '$updatedAt INTEGER NOT NULL, '
      'PRIMARY KEY ($entityType))';
  static const createSettings =
      'CREATE TABLE IF NOT EXISTS $settings ('
      '$key TEXT NOT NULL, '
      '$value TEXT NOT NULL, '
      '$updatedAt INTEGER NOT NULL, '
      'PRIMARY KEY ($key))';
}
