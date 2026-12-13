import 'package:drift/drift.dart';
import 'package:offline_sync_kit/drift.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    this.body,
    this.rowVersion = 0,
  });

  final int id;
  final String title;
  final String? body;
  final int rowVersion;
}

/// A host database: the kit tables (through [SyncKitMigrations]) plus one
/// consumer table. Hand-written, so the tests need no code generation.
class NotesDatabase extends GeneratedDatabase {
  NotesDatabase(super.e);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await SyncKitMigrations.create(m);
      await customStatement(
        'CREATE TABLE notes (id INTEGER NOT NULL PRIMARY KEY, '
        'title TEXT NOT NULL, body TEXT NULL, row_version INTEGER NOT NULL)',
      );
    },
  );

  Future<List<Note>> allNotes() async => [
    for (final r in await customSelect('SELECT * FROM notes ORDER BY id').get())
      Note(
        id: r.read<int>('id'),
        title: r.read<String>('title'),
        body: r.readNullable<String>('body'),
        rowVersion: r.read<int>('row_version'),
      ),
  ];
}
