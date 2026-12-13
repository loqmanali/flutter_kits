import 'package:offline_sync_kit/offline_sync_kit.dart';

/// `dart run example/main.dart`: one sync against a scripted server, into
/// memory. A real app uses `DioSyncTransport` and `DriftSyncStore`.
Future<void> main() async {
  final notes = MapHandler();
  final engine = SyncEngine(
    client: SyncClient(ScriptedServer()),
    store: InMemorySyncStore(),
    datasets: [DatasetSpec('notes', notes)],
  );

  final outcome = await engine.sync();

  print('${outcome.status.name}: ${outcome.rowsApplied}');
  for (final row in notes.rows.values) {
    print('  ${row['id']} ${row['title']}');
  }
}

/// Upserts by id, which is what every handler must do.
class MapHandler implements DatasetHandler {
  final rows = <Object, WireRow>{};

  @override
  Future<void> applyChanges(List<WireRow> incoming) async {
    for (final row in incoming) {
      rows[row['id']!] = row;
    }
  }

  @override
  Future<int> applyDeletes(List<Object> ids) async =>
      ids.where((id) => rows.remove(id) != null).length;

  @override
  Future<int> heldRowCount() async => rows.length;

  @override
  Future<void> reset() async => rows.clear();
}

class ScriptedServer implements SyncTransport {
  @override
  Future<SyncHttpResponse> get(
    String path, {
    Map<String, Object?> query = const {},
  }) async {
    const time = '2026-01-01T00:00:00Z';
    final data = switch (path) {
      'bootstrap' => <String, Object?>{
        'contract_version': 1,
        'server_time': time,
        'datasets': <String, Object?>{
          'notes': <String, Object?>{
            'readable': true,
            'writable': false,
            'scoped': false,
          },
        },
        'feature_flags': <String, Object?>{'offline_sync_enabled': true},
      },
      'pull' => <String, Object?>{
        'entity': 'notes',
        'changes': <Object?>[
          <String, Object?>{'id': 1, 'title': 'first note'},
          <String, Object?>{'id': 2, 'title': 'second note'},
        ],
        'deleted': <Object?>[],
        'next_cursor': 'c1',
        'has_more': false,
        'server_time': time,
      },
      _ => null,
    };
    return data == null
        ? const SyncHttpResponse(404, null)
        : SyncHttpResponse(200, <String, Object?>{
            'success': true,
            'data': data,
          });
  }
}
