import 'package:offline_sync_kit/src/store/setting_keys.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';

/// What the stored schema token says about the one the server sent now.
enum SchemaVerdict { noToken, firstSight, current, changed }

/// The server-owned payload contract of each dataset.
/// The token is opaque: compared for equality, stored per dataset.
///
/// First sight is stored at once and never re-baselines. A change resets that
/// dataset's cursor to null (rows stay until replaced) and the new token is
/// stored by [finish] only after its pass ended, so a crash in between still
/// sees the change next run.
///
/// Scoped by wire: every call names one dataset registered with the engine
/// ([wires]); a wire that is not registered is a programming error, and the
/// reset of one dataset can never reach another (no dataset name is written
/// in this file).
class SchemaTokens {
  SchemaTokens(this._store, Iterable<String> wires) : _wires = {...wires};

  final SyncStore _store;
  final Set<String> _wires;

  void _registered(String wire) {
    if (!_wires.contains(wire)) {
      throw ArgumentError.value(wire, 'wire', 'not a registered dataset');
    }
  }

  Future<SchemaVerdict> check(String wire, String? server) async {
    _registered(wire);
    if (server == null) return SchemaVerdict.noToken;
    final stored = await _store.setting(SyncSettingKeys.schema(wire));
    if (stored == null) {
      await _store.setSetting(SyncSettingKeys.schema(wire), server);
      return SchemaVerdict.firstSight;
    }
    if (stored == server) return SchemaVerdict.current;
    // The marker keeps an interrupted pass resuming from its cursor instead
    // of restarting at every attempt.
    final started = SyncSettingKeys.schemaStarted(wire);
    if (await _store.setting(started) != server) {
      await _store.transaction(() async {
        await _store.setCursor(wire, null);
        await _store.setSetting(started, server);
      });
    }
    return SchemaVerdict.changed;
  }

  /// The pass of [wire] ended: [server] is now the token its rows follow.
  Future<void> finish(String wire, String server) {
    _registered(wire);
    return _store.setSetting(SyncSettingKeys.schema(wire), server);
  }
}
