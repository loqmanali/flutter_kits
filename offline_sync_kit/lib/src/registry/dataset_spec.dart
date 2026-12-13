import 'package:offline_sync_kit/src/contract/sync_id_kind.dart';
import 'package:offline_sync_kit/src/registry/dataset_handler.dart';

/// One dataset the host can store, by its wire name.
final class DatasetSpec {
  const DatasetSpec(
    this.wire,
    this.handler, {
    this.idKind = SyncIdKind.integer,
    this.handlerVersion = 1,
  });

  final String wire;
  final DatasetHandler handler;
  final SyncIdKind idKind;

  /// Bump when the handler starts reading a field it did not read before.
  final int handlerVersion;
}
