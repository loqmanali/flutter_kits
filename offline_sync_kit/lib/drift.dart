/// The Drift-backed [SyncStore] and its migrations. Needs the kit tables
/// from `package:offline_sync_kit/tables.dart` in the host's database
/// (listed in `@DriftDatabase(tables: [...])`, or created by [SyncKitMigrations]).
library;

export 'src/drift/drift_sync_store.dart';
export 'src/drift/sync_kit_migrations.dart';
