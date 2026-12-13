import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/money.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-collection-data.md
class CollectionData {
  CollectionData.fromJson(JsonMap json)
    : priceRange = json.object('price_range', PriceRange.fromJson),
      attributeCounts = json.list('attribute_counts', TermCount.fromJson),
      ratingCounts = json.list('rating_counts', RatingCount.fromJson),
      taxonomyCounts = json.list('taxonomy_counts', TermCount.fromJson);

  /// Null unless it was asked for; the lists are then empty.
  final PriceRange? priceRange;
  final List<TermCount> attributeCounts;
  final List<RatingCount> ratingCounts;
  final List<TermCount> taxonomyCounts;
}

class PriceRange {
  PriceRange._(JsonMap json, Currency currency)
    : min = Money.read(json, 'min_price', currency),
      max = Money.read(json, 'max_price', currency);

  factory PriceRange.fromJson(JsonMap json) =>
      PriceRange._(json, Currency.fromJson(json));

  final Money? min;
  final Money? max;
}

class TermCount {
  TermCount.fromJson(JsonMap json)
    : term = json.reqInt('term'),
      count = json.reqInt('count');

  final int term;
  final int count;
}

class RatingCount {
  RatingCount.fromJson(JsonMap json)
    : rating = json.reqInt('rating'),
      count = json.reqInt('count');

  final int rating;
  final int count;
}
