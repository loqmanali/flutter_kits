import 'package:woocommerce_kit/src/admin/models/admin_query.dart';

class AdminRefundQuery extends AdminDatedQuery {
  const AdminRefundQuery({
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
    this.parent,
    this.parentExclude,
    this.dp,
  });

  final List<int>? parent;
  final List<int>? parentExclude;
  final int? dp;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'parent': parent,
    'parent_exclude': parentExclude,
    'dp': dp,
  };
}
