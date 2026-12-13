import 'package:offline_sync_kit/src/contract/sync_revisions.dart';
import 'package:offline_sync_kit/src/engine/dataset_pull.dart';
import 'package:offline_sync_kit/src/engine/revision_gate.dart';
import 'package:offline_sync_kit/src/engine/schema_tokens.dart';
import 'package:offline_sync_kit/src/engine/sync_environment.dart';
import 'package:offline_sync_kit/src/engine/sync_outcome.dart';
import 'package:offline_sync_kit/src/errors/sync_exceptions.dart';
import 'package:offline_sync_kit/src/registry/dataset_spec.dart';
import 'package:offline_sync_kit/src/replica/emission_gate.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';
import 'package:offline_sync_kit/src/transport/sync_client.dart';

/// Runs one sync, in this order: handshake, kill switch, schema tokens,
/// revisions, then per readable dataset the host registered: pull, scope
/// reconcile, mark complete (or skip it when nothing changed).
class SyncEngine {
  SyncEngine({
    required this.client,
    required this.store,
    required List<DatasetSpec> datasets,
    this.env = const SyncEnvironment(),
    this.gate,
  }) : _specs = {for (final s in datasets) s.wire: s} {
    if (_specs.length != datasets.length) {
      throw ArgumentError.value(datasets, 'datasets', 'duplicate wire name');
    }
  }

  final SyncClient client;
  final SyncStore store;
  final SyncEnvironment env;

  /// Held per dataset while its pass writes, so replica streams of that
  /// dataset coalesce (and no other dataset's does). Null: no gating.
  final ReplicaEmissionGate? gate;
  final Map<String, DatasetSpec> _specs;
  Future<void> _tail = Future.value();
  var _cancellations = 0;

  /// Stops the running [sync] between pages, and every one still waiting; the
  /// applied pages stay applied.
  void cancel() => _cancellations++;

  /// [only] limits the run to those dataset wires.
  ///
  /// Throws the typed [SyncException] that stopped the run: [SyncDisabled],
  /// [SyncContractUnsupported], [SyncUnauthorized], [SyncForbidden], a second
  /// [SyncCursorExpired] / [SyncCursorReset], [SyncProtocolException], or
  /// whatever a handler threw. No answer at all is an `offline` outcome.
  ///
  /// Runs one at a time, in call order: two passes over one dataset could
  /// apply an older page after a newer tombstone and bring a row back for good.
  Future<SyncOutcome> sync({
    Set<String>? only,
    void Function(SyncProgress)? onProgress,
  }) {
    final asked = _cancellations;
    final run = _tail.then(
      (_) => _run(only, onProgress, () => asked != _cancellations),
    );
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  Future<SyncOutcome> _run(
    Set<String>? only,
    void Function(SyncProgress)? onProgress,
    bool Function() isCancelled,
  ) async {
    final rows = <String, int>{};
    final unregistered = <String>[];
    final skipped = <String>[];
    SyncOutcome outcome(SyncRunStatus status) => SyncOutcome(
      status: status,
      rowsApplied: rows,
      unregistered: unregistered,
      skipped: skipped,
    );

    if (!env.isOnline()) return outcome(SyncRunStatus.offline);
    try {
      final handshake = await client.bootstrap();
      if (!handshake.flags.offlineSyncEnabled) {
        throw const SyncDisabled('offline sync is turned off by the server');
      }
      final readable = {
        for (final e in handshake.datasets.entries)
          if (e.value.readable && (only == null || only.contains(e.key))) e.key,
      };
      unregistered.addAll(readable.where((w) => !_specs.containsKey(w)));

      final planned = [
        for (final spec in _specs.values)
          if (readable.contains(spec.wire)) spec,
      ];
      final schemas = SchemaTokens(store, _specs.keys);
      final verdicts = {
        for (final spec in planned)
          spec.wire: await schemas.check(
            spec.wire,
            handshake.datasets[spec.wire]!.schema,
          ),
      };
      final revGate = RevisionGate(
        store,
        planned.isEmpty
            ? SyncRevisions.none()
            : await client.revisions([for (final s in planned) s.wire]),
        env.clock,
      );

      for (final spec in planned) {
        final wire = spec.wire;
        final contract = handshake.datasets[wire]!;
        final changed = verdicts[wire] == SchemaVerdict.changed;
        if (isCancelled()) return outcome(SyncRunStatus.cancelled);
        if (!changed &&
            await revGate.canSkip(
              wire,
              scoped: contract.scoped,
              config: handshake.config,
            )) {
          skipped.add(wire);
          continue;
        }
        final result = await DatasetPull(
          spec: spec,
          scoped: contract.scoped,
          client: client,
          store: store,
          config: handshake.config,
          env: env,
          gate: gate,
          isCancelled: isCancelled,
          onProgress: onProgress,
        ).run();
        rows[wire] = result.rows;
        if (result.paused) return outcome(SyncRunStatus.cancelled);
        if (changed) await schemas.finish(wire, contract.schema!);
        if (result.complete) await revGate.remember(wire);
      }
    } on SyncOfflineException {
      return outcome(SyncRunStatus.offline);
    }
    return outcome(SyncRunStatus.completed);
  }
}
