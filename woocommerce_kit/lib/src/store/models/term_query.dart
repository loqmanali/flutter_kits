import 'package:woocommerce_kit/src/store/models/product_query.dart';

/// The tag list parameters:
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-tags.md
class TagQuery {
  const TagQuery({
    this.page,
    this.perPage,
    this.search,
    this.include,
    this.exclude,
    this.order,
    this.orderBy,
    this.hideEmpty,
  });

  final int? page;
  final int? perPage;
  final String? search;
  final List<int>? include;
  final List<int>? exclude;
  final SortOrder? order;

  /// `name`, `slug` or `count`.
  final String? orderBy;
  final bool? hideEmpty;

  Map<String, Object?> toQuery() => {
    'page': page,
    'per_page': perPage,
    'search': search,
    'include': include,
    'exclude': exclude,
    'order': order?.name,
    'orderby': orderBy,
    'hide_empty': hideEmpty,
  };
}

/// Categories and brands also filter by [parent]:
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-categories.md
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-brands.md
class TermQuery extends TagQuery {
  const TermQuery({
    super.page,
    super.perPage,
    super.search,
    super.include,
    super.exclude,
    super.order,
    super.orderBy,
    super.hideEmpty,
    this.parent,
  });

  final int? parent;

  @override
  Map<String, Object?> toQuery() => {...super.toQuery(), 'parent': parent};
}
