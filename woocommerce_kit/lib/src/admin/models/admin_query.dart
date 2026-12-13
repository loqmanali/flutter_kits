import 'package:woocommerce_kit/src/store/models/product_query.dart';

/// The parameters every paged admin list takes. Text values are passed as
/// written; each resource's page lists the allowed ones.
class AdminQuery {
  const AdminQuery({
    this.context,
    this.page,
    this.perPage,
    this.offset,
    this.search,
    this.include,
    this.exclude,
    this.order,
    this.orderBy,
  });

  /// `view` or `edit`.
  final String? context;
  final int? page;
  final int? perPage;
  final int? offset;
  final String? search;
  final List<int>? include;
  final List<int>? exclude;
  final SortOrder? order;
  final String? orderBy;

  Map<String, Object?> toQuery() => {
    'context': context,
    'page': page,
    'per_page': perPage,
    'offset': offset,
    'search': search,
    'include': include,
    'exclude': exclude,
    'order': order?.name,
    'orderby': orderBy,
  };
}

/// Lists that can also be limited by publication date.
class AdminDatedQuery extends AdminQuery {
  const AdminDatedQuery({
    super.context,
    super.page,
    super.perPage,
    super.offset,
    super.search,
    super.include,
    super.exclude,
    super.order,
    super.orderBy,
    this.after,
    this.before,
    this.datesAreGmt,
  });

  final DateTime? after;
  final DateTime? before;
  final bool? datesAreGmt;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'after': after?.toIso8601String(),
    'before': before?.toIso8601String(),
    'dates_are_gmt': datesAreGmt,
  };
}
