import 'package:woocommerce_kit/src/admin/models/admin_query.dart';

class AdminCustomerQuery extends AdminQuery {
  const AdminCustomerQuery({
    super.context,
    super.page,
    super.perPage,
    super.offset,
    super.search,
    super.include,
    super.exclude,
    super.order,
    super.orderBy,
    this.email,
    this.role,
  });

  final String? email;
  final String? role;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'email': email,
    'role': role,
  };
}
