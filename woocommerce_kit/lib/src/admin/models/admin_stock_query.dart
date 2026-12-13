import 'package:woocommerce_kit/src/admin/models/admin_query.dart';

/// The filters products and variations share.
class AdminStockQuery extends AdminDatedQuery {
  const AdminStockQuery({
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
    this.slug,
    this.status,
    this.includeStatus,
    this.excludeStatus,
    this.sku,
    this.taxClass,
    this.onSale,
    this.minPrice,
    this.maxPrice,
    this.stockStatus,
    this.virtual,
    this.downloadable,
  });

  final List<int>? parent;
  final List<int>? parentExclude;
  final String? slug;
  final String? status;
  final List<String>? includeStatus;
  final List<String>? excludeStatus;
  final String? sku;
  final String? taxClass;
  final bool? onSale;
  final String? minPrice;
  final String? maxPrice;
  final String? stockStatus;
  final bool? virtual;
  final bool? downloadable;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'parent': parent,
    'parent_exclude': parentExclude,
    'slug': slug,
    'status': status,
    'include_status': includeStatus,
    'exclude_status': excludeStatus,
    'sku': sku,
    'tax_class': taxClass,
    'on_sale': onSale,
    'min_price': minPrice,
    'max_price': maxPrice,
    'stock_status': stockStatus,
    'virtual': virtual,
    'downloadable': downloadable,
  };
}
