# Changelog

## 0.5.0-dev

First release in this repository. Read path only: there is no outbox or push.

- Wire models parsed strictly, sealed `SyncException` hierarchy, `SyncClient`
  over a `SyncTransport` (`DioSyncTransport` in `dio.dart`).
- `SyncEngine`: handshake, kill switch, schema tokens, revisions check,
  per-dataset pull with cursors and tombstones, scope reconcile, 409/422
  recovery, cancel.
- `SyncStore`: in-memory and Drift implementations; Drift table declarations in
  `tables.dart`.
- `ReplicaReader` offline-first stream, `PullQueue`, `ReplicaEmissionGate`.

Fixed before this release:

- A scope manifest whose `count` differs from its id list is refused instead of
  purging the rows it left out.
- A replica whose scope re-baseline did not finish is no longer left marked
  `complete`.
- `SyncEngine.sync` calls run one at a time; overlapping passes could bring a
  deleted row back for good.
