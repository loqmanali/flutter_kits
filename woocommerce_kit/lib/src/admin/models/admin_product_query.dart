import 'package:woocommerce_kit/src/admin/models/admin_stock_query.dart';

class AdminProductQuery extends AdminStockQuery {
  const AdminProductQuery({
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
    super.parent,
    super.parentExclude,
    super.slug,
    super.status,
    super.includeStatus,
    super.excludeStatus,
    super.sku,
    super.taxClass,
    super.onSale,
    super.minPrice,
    super.maxPrice,
    super.stockStatus,
    super.virtual,
    super.downloadable,
    this.searchFields,
    this.type,
    this.includeTypes,
    this.excludeTypes,
    this.featured,
    this.category,
    this.tag,
    this.shippingClass,
    this.attribute,
    this.attributeTerm,
  });

  final DateTime? modifiedAfter;
  final DateTime? modifiedBefore;
  final List<String>? searchFields;
  final String? type;
  final List<String>? includeTypes;
  final List<String>? excludeTypes;
  final bool? featured;
  final String? category;
  final String? tag;
  final String? shippingClass;
  final String? attribute;
  final String? attributeTerm;

  @override
  Map<String, Object?> toQuery() => {
    ...super.toQuery(),
    'modified_after': modifiedAfter?.toIso8601String(),
    'modified_before': modifiedBefore?.toIso8601String(),
    'search_fields': searchFields,
    'type': type,
    'include_types': includeTypes,
    'exclude_types': excludeTypes,
    'featured': featured,
    'category': category,
    'tag': tag,
    'shipping_class': shippingClass,
    'attribute': attribute,
    'attribute_term': attributeTerm,
  };
}
