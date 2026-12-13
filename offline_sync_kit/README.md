# offline_sync_kit

Pure-Dart client for the **read path** of an offline-sync wire contract:
handshake, per-dataset pull with cursors and tombstones, scope reconcile, typed
errors. No Flutter import. The network and the storage are interfaces; Dio and
Drift implementations are included.

**Status: 0.5.0-dev.** Pre-release, the API may change. There is no outbox and
no push. No server implementation is published with it: yours has to follow the
[wire contract](#wire-contract) below.

```yaml
dependencies:
  offline_sync_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: offline_sync_kit
      ref: <commit SHA>
```

A runnable console example with a scripted server is in
[example/](example/main.dart): `dart run example/main.dart`.

## Use

```dart
final dio = Dio(BaseOptions(
  baseUrl: 'https://host/api/sync',
  connectTimeout: const Duration(seconds: 10), // Dio has no timeout by default
  receiveTimeout: const Duration(seconds: 30),
));
final engine = SyncEngine(
  client: SyncClient(DioSyncTransport(dio, token: () async => myToken)), // dio.dart
  store: DriftSyncStore(db),                                            // drift.dart
  datasets: [DatasetSpec('notes', NotesHandler(db))],
);
await engine.sync(); // throws the typed SyncException that stopped it
```

- `DatasetHandler.applyChanges` MUST upsert by id: the server may send a row
  again, and the engine may apply a page twice. `WireRow` (a `Map`) exists only
  there; parse it into your own model. A scoped dataset needs a
  `ScopedDatasetHandler`.
- A page's rows, tombstones and new cursor are applied in one
  `SyncStore.transaction`. A Drift handler must write through the same database
  object as the store, or they are not atomic.
- `sync` ends with a `SyncOutcome` (`completed`, `offline`, `cancelled`) or
  throws: `SyncDisabled` (423 or kill switch), `SyncContractUnsupported` (426),
  `SyncUnauthorized` (401), `SyncForbidden` (403), a second `SyncCursorExpired`
  (422) or `SyncCursorReset` (409), `SyncProtocolException`, or whatever a
  handler threw. Calls run one at a time, in call order.

## Accounts and sign-out

The kit knows nothing about users and has **no wipe call**. Cursors, revisions
and your rows belong to whoever synced them. Use one database file per account,
or delete the sync tables and your dataset tables on sign-out. Otherwise the
next user is shown the previous user's rows and syncs from their cursor.

## What is stored, and encryption

`sync_metadata` holds, per dataset, the cursor, scope revision, timestamps and
`last_error`; `sync_settings` holds schema and data revisions and the server's
extra scope keys. No token is stored. Nothing is encrypted by the kit: open the
database encrypted (for example with `local_db_kit`) if the rows are sensitive.

`last_error` and `SyncLogger.error` receive the thrown object as it is. A
database exception from your handler can carry the row values it was writing,
so do not send that logger to a crash or analytics service unfiltered.

## Drift store

List the kit tables beside yours and `m.createAll()` creates them:

```dart
import 'package:offline_sync_kit/tables.dart';

@DriftDatabase(tables: [SyncMetadata, SyncSettings, Notes])
class AppDb extends _$AppDb { ... }
```

The kit ships a `build.yaml` that makes `drift_dev` analyse its tables, so the
listing works across packages; the kit itself ships no generated code. Without
listing them, call `SyncKitMigrations.create(m)` in `onCreate` (or
`upgrade(m, from, to)`, the kit's own version, 1).

## Replica stream, queue, gate

```dart
final gate = ReplicaEmissionGate(); // one per engine
final engine = SyncEngine(client: client, store: store, datasets: specs, gate: gate);
final queue = PullQueue(engine, onlineChanges: online$, foregroundChanges: foreground$);
final reader = ReplicaReader(store: store, gate: gate, refresh: (wire) async {
  final outcome = await queue.request(only: {wire});
  // Returning normally means "the server answered".
  if (outcome.status == SyncRunStatus.offline) {
    throw const SyncOfflineException('no answer');
  }
});
reader.watch<List<Note>>('notes', local: db.watchNotes(), hasContent: (n) => n.isNotEmpty);
```

- `watch` emits the local value at once, refreshes in the background when it is
  not known to be whole or is older than `ReplicaFreshness.freshFor(wire)`, and
  never throws into the stream: a failure is a `ReplicaStatus`.
  `engine.replica<T>(wire, ...)` is the same without a queue.
- `PullQueue`: identical requests coalesce, a user refresh jumps ahead of
  background ones, `cancel()` stops the running pass and drops the waiting ones.
- `ReplicaEmissionGate`: while a pass writes dataset X, only X's streams thin
  out.

## Wire contract

Every request is a GET with `Authorization: Bearer` and `X-Sync-Contract: 1`.
A success body is `{"success": true, "data": {...}}`; an error body is
`{"success": false, "message": "...", "errors": {"code": "..."}}`. Cursors,
revisions and schema tokens are opaque strings. Example bodies are in
[test/fixtures/](test/fixtures).

| Request | `data` |
|---|---|
| `bootstrap` | `contract_version`, `server_time`, `datasets.<name>` {`readable`, `writable`, `scoped`, `schema`?}, `feature_flags.offline_sync_enabled` (absent means off), `sync_config`?, `enabled_modules`?, `cursors`? |
| `pull?entity&limit&cursor` | `entity`, `changes[]` (objects with `id`), `deleted[]` {`id`, `deleted_at`?}, `next_cursor`, `has_more`, `server_time`, `scope_revision`? |
| `revisions?data=1&entities=a,b` | `revisions` (scope), `data_revisions`, `server_time`; a 404 means "no such endpoint" |
| `scope?entity` | `entity`, `scope_revision`, `ids[]`, `count` (must equal the length of `ids`), `server_time`; other keys are stored unread |

Statuses: 401; 403; 409 `reset_required` (drop the dataset, start over); 422
`cursor_expired` or `invalid_cursor` (start over, keep rows); 423
`sync_disabled`; 426 `unsupported_contract`.

## Known limits

- Rows of a dataset that stops being `readable` stay on the device.
- After an expired cursor or a schema change, rows deleted on the server longer
  ago than it keeps tombstones stay on the device (unscoped datasets).
- One failing dataset stops the run; the datasets after it are not pulled.
- `ReplicaFreshness` does not read the handshake's `sync_config`.
- `DioSyncTransport` reports every Dio failure as offline, a bad TLS
  certificate included. It does not require `https`.

## Develop

```bash
dart pub get && dart analyze && dart test
bash tool/check_drift_recipe.sh   # builds a throwaway consumer with build_runner
```

## Next to local_db_kit

`local_db_kit` has its own sync layer: an outbox that pushes with retry and
backoff, and a simple pull with timestamp conflict resolution. This kit is a
pull-only client for a specific contract. Both export `SyncEngine`,
`SyncConfig` and `SyncPhase`, so import one of them with a prefix. Do not let
both pull the same data.
