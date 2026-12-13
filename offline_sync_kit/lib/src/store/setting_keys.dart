/// The `SyncStore.setting` keys the engine writes.
abstract final class SyncSettingKeys {
  /// The server's payload-contract token of [wire] this device last finished.
  static String schema(String wire) => 'dataset_schema.$wire';

  /// The schema token a re-baseline was already started for, so an interrupted
  /// pass resumes from its cursor instead of restarting at every attempt.
  static String schemaStarted(String wire) => 'dataset_schema_started.$wire';

  /// The server's data revision observed before the last pass of [wire] that
  /// ended complete.
  static String dataRevision(String wire) => 'data_revision.$wire';

  /// The server's extra scope keys of [wire] (kept opaque, as JSON).
  static String scopeExtra(String wire) => 'scope_extra.$wire';
}
