// spec: WOO-21, WOO-6
import 'package:woocommerce_kit/src/admin/admin_client.dart';
import 'package:woocommerce_kit/src/admin/models/admin_batch.dart';
import 'package:woocommerce_kit/src/admin/models/admin_customer.dart';
import 'package:woocommerce_kit/src/admin/models/admin_customer_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_customer_query.dart';
import 'package:woocommerce_kit/src/core/page.dart';

/// https://woocommerce.github.io/woocommerce-rest-api-docs/#customers
extension AdminCustomersApi on WooAdminClient {
  Future<WooPage<AdminCustomer>> customers([
    AdminCustomerQuery query = const AdminCustomerQuery(),
  ]) => fetchPage('customers', AdminCustomer.fromJson, query: query.toQuery());

  Future<AdminCustomer> customer(int id) =>
      fetch('customers/$id', AdminCustomer.fromJson);

  Future<AdminCustomer> createCustomer(AdminCustomerDraft draft) => fetch(
    'customers',
    AdminCustomer.fromJson,
    method: 'POST',
    body: draft.toJson(),
  );

  Future<AdminCustomer> updateCustomer(int id, AdminCustomerDraft draft) =>
      fetch(
        'customers/$id',
        AdminCustomer.fromJson,
        method: 'PUT',
        body: draft.toJson(),
      );

  /// A customer cannot be trashed: this removes it for good.
  /// [reassign] is the user who receives the customer's posts.
  Future<AdminCustomer> deleteCustomer(int id, {int? reassign}) => fetch(
    'customers/$id',
    AdminCustomer.fromJson,
    method: 'DELETE',
    query: {'force': true, 'reassign': reassign},
  );

  /// The docs give no `force` for a batch: treat its deletions as permanent.
  Future<AdminBatch<AdminCustomer>> batchCustomers({
    List<AdminCustomerDraft> create = const [],
    Map<int, AdminCustomerDraft> update = const {},
    List<int> delete = const [],
  }) => fetchBatch(
    'customers',
    AdminCustomer.fromJson,
    create: create,
    update: update,
    delete: delete,
  );
}
