// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_order_note.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#order-notes
///
/// Notes cannot be updated or sent in batches.
extension AdminOrderNotesApi on WooAdminClient {
  /// [type] is `any`, `customer` or `internal`.
  Future<WooPage<AdminOrderNote>> orderNotes(
    int orderId, {
    String? context,
    String? type,
  }) => fetchPage(
    'orders/$orderId/notes',
    AdminOrderNote.fromJson,
    query: {'context': context, 'type': type},
  );

  Future<AdminOrderNote> orderNote(int orderId, int id) =>
      fetch('orders/$orderId/notes/$id', AdminOrderNote.fromJson);

  /// With [customerNote] the customer sees the note and is notified.
  /// [addedByUser] attributes it to the key's user instead of the system.
  Future<AdminOrderNote> createOrderNote(
    int orderId,
    String note, {
    bool? customerNote,
    bool? addedByUser,
  }) => fetch(
    'orders/$orderId/notes',
    AdminOrderNote.fromJson,
    method: 'POST',
    body: {
      'note': note,
      'customer_note': ?customerNote,
      'added_by_user': ?addedByUser,
    },
  );

  /// A note cannot be trashed: this removes it for good.
  Future<AdminOrderNote> deleteOrderNote(int orderId, int id) => fetch(
    'orders/$orderId/notes/$id',
    AdminOrderNote.fromJson,
    method: 'DELETE',
    query: {'force': true},
  );
}
