import 'package:offline_sync_kit/src/contract/pull_page.dart';

/// The host's side of one dataset: where its rows live.
abstract interface class DatasetHandler {
  /// MUST upsert by id. The server re-sends rows inside its settle window and
  /// the engine may re-apply a page, so applying a row twice leaves one row.
  Future<void> applyChanges(List<WireRow> rows);

  /// Delete by id; idempotent. Returns how many rows were removed.
  Future<int> applyDeletes(List<Object> ids);

  /// Rows this device holds of the dataset (for progress).
  Future<int> heldRowCount();

  /// The server wiped the dataset (409): drop every held row.
  Future<void> reset();
}

/// A dataset whose authorised set can change without its rows changing
/// Used by the scope reconcile.
abstract interface class ScopedDatasetHandler implements DatasetHandler {
  /// Delete every held row whose id is not in [authorized].
  Future<void> retainAuthorized(Set<Object> authorized);

  /// Ids in [authorized] this device does not hold.
  Future<Set<Object>> missingFrom(Set<Object> authorized);
}
