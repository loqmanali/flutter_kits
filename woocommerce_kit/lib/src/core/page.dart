// spec: WOO-5
import 'package:woocommerce_kit/src/core/response.dart';

/// One page of a list, with the totals of the whole collection.
class WooPage<T> {
  const WooPage({
    required this.items,
    required this.total,
    required this.totalPages,
  });

  /// Reads `X-WP-Total` and `X-WP-TotalPages`. Unpaged endpoints send neither,
  /// so the answer is then the whole collection.
  factory WooPage.from(List<T> items, WooResponse response) => WooPage(
    items: items,
    total: int.tryParse(response.header('x-wp-total') ?? '') ?? items.length,
    totalPages:
        int.tryParse(response.header('x-wp-totalpages') ?? '') ??
        (items.isEmpty ? 0 : 1),
  );

  final List<T> items;
  final int total;
  final int totalPages;
}
