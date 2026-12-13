import 'package:drift/drift.dart';

/// A host that has not (yet) created the kit tables: for the migrations test.
class BareDatabase extends GeneratedDatabase {
  BareDatabase(super.e);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;
}
