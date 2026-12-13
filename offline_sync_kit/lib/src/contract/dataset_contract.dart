import 'package:offline_sync_kit/src/contract/json_read.dart';

/// What the handshake says about one dataset.
final class DatasetContract {
  const DatasetContract({
    required this.readable,
    required this.writable,
    required this.scoped,
    this.schema,
  });

  factory DatasetContract.fromJson(Object? raw, String at) {
    final json = asObject(raw, at);
    final schema = optional<String>(json, 'schema', at);
    return DatasetContract(
      readable: required<bool>(json, 'readable', at),
      writable: required<bool>(json, 'writable', at),
      scoped: required<bool>(json, 'scoped', at),
      schema: schema == null || schema.isEmpty ? null : schema,
    );
  }

  final bool readable;
  final bool writable;
  final bool scoped;

  /// Opaque payload-contract token; null when the server sends none.
  final String? schema;
}
