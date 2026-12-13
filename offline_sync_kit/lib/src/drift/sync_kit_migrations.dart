import 'package:drift/drift.dart';
import 'package:offline_sync_kit/src/drift/sync_sql.dart';

/// The kit's own tables, for a host's `MigrationStrategy`. Every step is
/// `CREATE TABLE IF NOT EXISTS`, so calling one twice, or on a database that
/// already got the tables through `m.createAll()`, changes nothing.
abstract final class SyncKitMigrations {
  /// Version of the kit's own tables. Starts at 1; a later kit release that
  /// changes them adds one additive step to [upgrade] and bumps this.
  static const schemaVersion = 1;

  /// A fresh database (`onCreate`), if the host does not use `m.createAll()`.
  static Future<void> create(Migrator m) async {
    await m.database.customStatement(SyncSql.createMetadata);
    await m.database.customStatement(SyncSql.createSettings);
  }

  /// Brings the kit tables from [from] to [to]; `from` is 0 for a database
  /// that never had them. The versions are the kit's ([schemaVersion]), not
  /// the host's: map your own version steps to them.
  static Future<void> upgrade(Migrator m, int from, int to) async {
    if (from < 1 && to >= 1) await create(m);
  }
}
