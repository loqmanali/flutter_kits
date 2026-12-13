import 'package:woocommerce_kit/src/admin/models/admin_query.dart';

class AdminCouponQuery extends AdminDatedQuery {
  const AdminCouponQuery({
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
    this.code,
  });

  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;
  final String? code;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'modified_after': modifiedAfter?.toIso8601String(),
    'modified_before': modifiedBefore?.toIso8601String(),
    'code': code,
  };
}
