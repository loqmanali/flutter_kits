#!/usr/bin/env bash
# Checks what only code generation can show, in a throwaway consumer package:
#   1. a consumer can list SyncMetadata / SyncSettings in its @DriftDatabase
#      (the kit's build.yaml is what makes drift_dev resolve them);
#   2. the hand-written DDL of SyncKitMigrations equals what Drift creates.
# The kit ships no generated code, so this is not part of `dart test`.
set -eu

KIT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$(mktemp -d)"
trap 'rm -rf "$APP"' EXIT
mkdir -p "$APP/lib" "$APP/test"

cat > "$APP/pubspec.yaml" <<YAML
name: recipe_consumer
publish_to: none
environment:
  sdk: ^3.13.0
dependencies:
  drift: ^2.33.0
  offline_sync_kit:
    path: $KIT
dev_dependencies:
  build_runner: ^2.15.0
  drift_dev: ^2.33.0
  sqlite3: ^3.3.0
  test: ^1.25.0
YAML

cat > "$APP/lib/db.dart" <<'DART'
import 'package:drift/drift.dart';
import 'package:offline_sync_kit/tables.dart';

part 'db.g.dart';

@DriftDatabase(tables: [SyncMetadata, SyncSettings])
class Db extends _$Db {
  Db(super.e);

  @override
  int get schemaVersion => 1;
}
DART

cat > "$APP/test/recipe_test.dart" <<'DART'
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:offline_sync_kit/drift.dart';
import 'package:recipe_consumer/db.dart';
import 'package:test/test.dart';

class Bare extends GeneratedDatabase {
  Bare(super.e);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;
}

Future<List<String>> shape(GeneratedDatabase d, String table) async => [
  for (final r in await d.customSelect('PRAGMA table_info($table)').get())
    '${r.read<String>('name')}:${r.read<String>('type')}:'
        '${r.read<int>('notnull')}:${r.read<int>('pk')}',
];

void main() {
  test('listed kit tables equal SyncKitMigrations', () async {
    final listed = Db(NativeDatabase.memory());
    final bare = Bare(NativeDatabase.memory());
    addTearDown(listed.close);
    addTearDown(bare.close);
    await bare.customSelect('select 1').get();
    await SyncKitMigrations.create(Migrator(bare));
    for (final table in ['sync_metadata', 'sync_settings']) {
      final drift = await shape(listed, table);
      expect(drift, isNotEmpty, reason: '$table was not generated');
      expect(await shape(bare, table), drift, reason: table);
    }
  });
}
DART

cd "$APP"
dart pub get > /dev/null
dart run build_runner build > build.log 2>&1 || { cat build.log; exit 1; }
dart test --reporter failures-only
