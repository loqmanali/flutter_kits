// spec: WOO-21
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

/// The answer to a batch call. A batch succeeds as a whole even when some of
/// its items fail, so check [errors].
class AdminBatch<T> {
  const AdminBatch({
    required this.created,
    required this.updated,
    required this.deleted,
    required this.errors,
  });

  final List<T> created;
  final List<T> updated;
  final List<T> deleted;
  final List<AdminBatchError> errors;
}

/// One item of a batch that was refused.
class AdminBatchError {
  const AdminBatchError({
    required this.operation,
    required this.id,
    required this.code,
    required this.message,
  });

  /// `create`, `update` or `delete`.
  final String operation;

  /// 0 or null for a refused creation.
  final int? id;
  final String code;
  final String message;
}

extension AdminBatchCall on WooAdminClient {
  /// `POST <path>/batch`. WooCommerce takes up to 100 objects by default.
  Future<AdminBatch<T>> fetchBatch<T>(
    String path,
    T Function(JsonMap json) parse, {
    List<AdminDraft> create = const [],
    Map<int, AdminDraft> update = const {},
    List<int> delete = const [],
  }) => fetch(
    '$path/batch',
    (json) {
      final errors = <AdminBatchError>[];
      List<T> read(String operation) {
        final items = <T>[];
        for (final item in json.maps(operation)) {
          final error = item.optMap('error');
          if (error == null) {
            items.add(parse(item));
          } else {
            errors.add(
              AdminBatchError(
                operation: operation,
                // A variation batch names a refused deletion as
                // `{id, product_id, force}`.
                id: switch (item['id']) {
                  final JsonMap key => key.optInt('id'),
                  _ => item.optInt('id'),
                },
                code: error.string('code'),
                message: error.text('message'),
              ),
            );
          }
        }
        return items;
      }

      return AdminBatch(
        created: read('create'),
        updated: read('update'),
        deleted: read('delete'),
        errors: errors,
      );
    },
    method: 'POST',
    body: {
      if (create.isNotEmpty)
        'create': [for (final draft in create) draft.toJson()],
      if (update.isNotEmpty)
        'update': [
          for (final MapEntry(:key, :value) in update.entries)
            {'id': key, ...value.toJson()},
        ],
      if (delete.isNotEmpty) 'delete': delete,
    },
  );
}
