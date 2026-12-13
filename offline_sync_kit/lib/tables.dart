/// The kit's Drift tables. List them in your own `@DriftDatabase(tables: [...])`
/// and run `build_runner` once. The kit's `build.yaml` is what lets drift_dev
/// resolve them from another package; the kit ships no generated code.
library;

export 'src/drift/sync_tables.dart';
