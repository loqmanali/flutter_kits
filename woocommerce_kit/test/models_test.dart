// spec: WOO-14
import 'package:test/test.dart';
import 'package:woocommerce_kit/store.dart';

import 'support/fixtures.dart';

void main() {
  test('money stays in minor units, with its currency', () {
    final prices = Product.fromJson(product).prices!;

    expect(prices.price!.minorUnits, 1105);
    expect(prices.salePrice, isNull);
    expect((prices.currency.code, prices.currency.minorUnit), ('USD', 2));
  });

  test('a price that is not an integer is refused', () {
    expect(
      () => Product.fromJson({
        ...product,
        'prices': {...money, 'price': '11.05'},
      }),
      throwsFormatException,
    );
  });

  test('entities are decoded in names and left in HTML', () {
    final read = Product.fromJson(product);

    expect(read.name, 'Flag & Pennant ’Pro’');
    expect(read.addToCartDescription, 'Add “Flag” to your cart');
    expect(read.description, '<p>Long &amp; detailed.</p>');
  });

  test('missing, null and empty-array fields are tolerated', () {
    final bare = Product.fromJson({
      'id': 1,
      'images': null,
      'prices': <Object?>[],
      'add_to_cart': <Object?>[],
    });

    expect(bare.name, '');
    expect(bare.images, isEmpty);
    expect(bare.prices, isNull);
    expect(Cart.fromJson(const {}).items, isEmpty);
  });

  test('a cart is read whole', () {
    final read = Cart.fromJson(cart);
    final item = read.items.single;
    final rate = read.shippingPackages.single.rates.single;

    expect(item.name, 'Beanie – Red');
    expect(item.totals!.total!.minorUnits, 3600);
    expect(item.variation.single.value, 'Red');
    expect(item.extensions, isEmpty);
    expect(read.coupons.single.totalDiscount!.minorUnits, 360);
    expect(read.totals!.totalShipping, isNull);
    expect(read.totals!.totalPrice!.minorUnits, 3240);
    expect(rate.metaData['Items'], 'Beanie × 2');
    expect(read.billingAddress!.email, 'shopper@example.com');
  });

  test('a variable product gives what is needed to choose and buy', () {
    final read = Product.fromJson(variableProduct);
    final color = read.attributes.first;
    final fit = read.attributes.last;
    final variation = read.variations.single;

    expect((read.type, read.parent, read.hasOptions), ('variable', 0, true));
    expect(read.prices!.priceRange!.min!.minorUnits, 1500);
    expect(read.prices!.priceRange!.max!.minorUnits, 2500);
    expect((color.taxonomy, color.hasVariations), ('pa_color', true));
    expect(
      (color.terms.first.slug, color.terms.first.isDefault),
      ('blue', true),
    );
    expect(color.terms.last.isDefault, isFalse);
    expect(fit.taxonomy, isNull);
    expect(variation.id, 91);
    expect(
      [for (final value in variation.attributes) (value.name, value.value)],
      [('Color', 'blue'), ('Fit', null)],
    );
    final limits = read.addToCartLimits!;
    expect((limits.minimum, limits.maximum, limits.multipleOf), (2, 10, 2));
  });

  test('order totals carry their own currency', () {
    final read = Order.fromJson(order);

    expect(read.totals!.totalPrice!.minorUnits, 3600);
    expect(read.totals!.currency.code, 'USD');
  });

  test('a review has both dates', () {
    final read = Review.fromJson(review);

    expect(read.dateCreatedGmt, DateTime.utc(2026, 1, 12, 15, 42, 14));
    expect(read.avatarUrls.keys, ['24']);
  });
}
