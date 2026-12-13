/// The product list parameters of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/products.md
/// Text values are passed as written; see that page for the allowed ones.
class ProductQuery {
  const ProductQuery({
    this.page,
    this.perPage,
    this.offset,
    this.search,
    this.slugs,
    this.skus,
    this.after,
    this.before,
    this.dateColumn,
    this.include,
    this.exclude,
    this.parent,
    this.parentExclude,
    this.type,
    this.featured,
    this.categories,
    this.categoryOperator,
    this.brands,
    this.brandOperator,
    this.tag,
    this.tagOperator,
    this.onSale,
    this.minPrice,
    this.maxPrice,
    this.stockStatus,
    this.attributes,
    this.attributeRelation,
    this.catalogVisibility,
    this.ratings,
    this.related,
    this.orderBy,
    this.order,
    this.extra = const {},
  });

  final int? page;
  final int? perPage;
  final int? offset;
  final String? search;
  final List<String>? slugs;
  final List<String>? skus;
  final DateTime? after;
  final DateTime? before;
  final String? dateColumn;
  final List<int>? include;
  final List<int>? exclude;
  final List<int>? parent;
  final List<int>? parentExclude;
  final String? type;
  final bool? featured;

  /// Ids or slugs, as are [brands].
  final List<String>? categories;
  final String? categoryOperator;
  final List<String>? brands;
  final String? brandOperator;
  final String? tag;
  final String? tagOperator;
  final bool? onSale;

  /// In minor units, as is [maxPrice].
  final int? minPrice;
  final int? maxPrice;
  final List<String>? stockStatus;
  final List<AttributeFilter>? attributes;
  final String? attributeRelation;
  final String? catalogVisibility;
  final List<int>? ratings;
  final int? related;
  final ProductOrderBy? orderBy;
  final SortOrder? order;

  /// Anything else, such as `_unstable_tax_my-taxonomy`.
  final Map<String, Object?> extra;

  Map<String, Object?> toQuery() => {
    'page': page,
    'per_page': perPage,
    'offset': offset,
    'search': search,
    'slug': slugs,
    'sku': skus,
    'after': after?.toIso8601String(),
    'before': before?.toIso8601String(),
    'date_column': dateColumn,
    'include': include,
    'exclude': exclude,
    'parent': parent,
    'parent_exclude': parentExclude,
    'type': type,
    'featured': featured,
    'category': categories,
    'category_operator': categoryOperator,
    'brand': brands,
    'brand_operator': brandOperator,
    'tag': tag,
    'tag_operator': tagOperator,
    'on_sale': onSale,
    'min_price': minPrice,
    'max_price': maxPrice,
    'stock_status': stockStatus,
    for (final (index, filter) in (attributes ?? const []).indexed) ...{
      'attributes[$index][attribute]': filter.attribute,
      'attributes[$index][term_id]': filter.termId,
      'attributes[$index][slug]': filter.slug,
      'attributes[$index][operator]': filter.operator,
    },
    'attribute_relation': attributeRelation,
    'catalog_visibility': catalogVisibility,
    'rating': ratings,
    'related': related,
    'orderby': orderBy?.wire,
    'order': order?.name,
    ...extra,
  };
}

/// One attribute filter: a taxonomy such as `pa_color` with a term id or slug.
class AttributeFilter {
  const AttributeFilter(
    this.attribute, {
    this.termId,
    this.slug,
    this.operator,
  });

  final String attribute;
  final int? termId;
  final String? slug;
  final String? operator;
}

enum SortOrder { asc, desc }

enum ProductOrderBy {
  date('date'),
  modified('modified'),
  id('id'),
  include('include'),
  title('title'),
  slug('slug'),
  price('price'),
  popularity('popularity'),
  rating('rating'),
  menuOrder('menu_order'),
  commentCount('comment_count');

  const ProductOrderBy(this.wire);

  final String wire;
}
