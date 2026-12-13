import 'package:woocommerce_kit/src/admin/models/admin_stock_query.dart';

class AdminVariationQuery extends AdminStockQuery {
  const AdminVariationQuery({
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
  });
}
