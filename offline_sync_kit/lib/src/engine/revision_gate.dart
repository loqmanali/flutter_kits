import 'package:offline_sync_kit/src/contract/sync_flags.dart';
import 'package:offline_sync_kit/src/contract/sync_revisions.dart';
import 'package:offline_sync_kit/src/store/completeness.dart';
import 'package:offline_sync_kit/src/store/setting_keys.dart';
import 'package:offline_sync_kit/src/store/sync_store.dart';

/// "Has anything changed?" for one run, from one `revisions` answer.
///
/// Tokens are opaque: any non-empty string is well
/// formed, compared for equality, never parsed. An empty or absent token means
/// "unknown", and unknown always pulls.
class RevisionGate {
  RevisionGate(this._store, this._revisions, this._clock);

  final SyncStore _store;
  final SyncRevisions _revisions;
  final DateTime Function() _clock;

  /// The server's data revision of [wire], null when it sent none.
  String? observed(String wire) => _token(_revisions.dataRevisions[wire]);

  /// True when pulling [wire] would learn nothing: its data revision equals
  /// the one stored after its last complete pass, the replica is complete,
  /// the last pass is inside the cursor TTL (older, the cursor may expire),
  /// and, for a scoped dataset, its scope revision did not move.
  Future<bool> canSkip(
    String wire, {
    required bool scoped,
    required SyncConfig config,
  }) async {
    final seen = observed(wire);
    if (seen == null) return false;
    if (seen != await _store.setting(SyncSettingKeys.dataRevision(wire))) {
      return false;
    }
    if (await _store.completeness(wire) != Completeness.complete) return false;
    final at = await _store.lastSyncedAt(wire);
    if (at == null) return false;
    if (_clock().difference(at) > Duration(days: config.cursorTtlDays)) {
      return false;
    }
    if (!scoped) return true;
    final scope = _token(_revisions.revisions[wire]);
    return scope != null && scope == (await _store.scope(wire))?.revision;
  }

  /// Remembers the revision observed BEFORE the pass, once the pass ended
  /// complete: a change landing during the pass then still shows next run.
  Future<void> remember(String wire) async {
    final seen = observed(wire);
    if (seen != null) {
      await _store.setSetting(SyncSettingKeys.dataRevision(wire), seen);
    }
  }

  static String? _token(String? raw) => raw == null || raw.isEmpty ? null : raw;
}
