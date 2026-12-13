import 'package:woocommerce_kit/src/admin/models/admin_query.dart';

class AdminOrderQuery extends AdminDatedQuery {
  const AdminOrderQuery({
    super.context,
    super.page,
    super.perPage,
    super.offset,
    super.search,
    super.include,
    super.exclude,
    super.order,
    super.orderBy,
    super.after,
    super.before,
    super.datesAreGmt,
    this.modifiedAfter,
    this.modifiedBefore,
    this.parent,
    this.parentExclude,
    this.status,
    this.customer,
    this.product,
    this.dp,
    this.createdVia,
  });

  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;
  final List<int>? parent;
  final List<int>? parentExclude;
  final List<String>? status;
  final int? customer;
  final int? product;
  final int? dp;
  final List<String>? createdVia;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'modified_after': modifiedAfter?.toIso8601String(),
    'modified_before': modifiedBefore?.toIso8601String(),
    'parent': parent,
    'parent_exclude': parentExclude,
    'status': status,
    'customer': customer,
    'product': product,
    'dp': dp,
    'created_via': createdVia,
  };
}
