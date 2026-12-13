import 'package:offline_sync_kit/src/replica/replica_status.dart';

/// One value of a replica stream: the local data and what is known about it.
///
/// The kit ships no freshness badge; a consumer builds its own from these
/// fields (`status`, `cachedAt`, `consecutiveRefreshFailures`).
final class ReplicaSnapshot<T> {
  const ReplicaSnapshot({
    required this.value,
    required this.cachedAt,
    required this.status,
    required this.refreshing,
    required this.hasContent,
    this.consecutiveRefreshFailures = 0,
    this.error,
  });

  /// Null only while nothing usable is known, or when [status] withdraws it.
  final T? value;

  /// When the server last confirmed the dataset; null when never.
  final DateTime? cachedAt;
  final ReplicaStatus status;

  /// A refresh is running now.
  final bool refreshing;

  /// [value] is non-null and the host says it holds something.
  final bool hasContent;

  /// Failed refreshes of this dataset since one last succeeded; shared by
  /// every reader of the dataset.
  final int consecutiveRefreshFailures;

  /// The failure behind [status], carried for display; never thrown.
  final Object? error;

  /// The same snapshot over converted data.
  ReplicaSnapshot<R> map<R>(R Function(T value) convert) => ReplicaSnapshot<R>(
    value: value == null ? null : convert(value as T),
    cachedAt: cachedAt,
    status: status,
    refreshing: refreshing,
    hasContent: hasContent,
    consecutiveRefreshFailures: consecutiveRefreshFailures,
    error: error,
  );

  @override
  String toString() =>
      'ReplicaSnapshot($status, value: $value, cachedAt: $cachedAt, '
      'refreshing: $refreshing, failures: $consecutiveRefreshFailures)';
}
