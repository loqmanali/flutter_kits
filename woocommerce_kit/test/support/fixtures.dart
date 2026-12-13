/// Shaped like the examples of the Store API documentation, with made-up data.
library;

const money = <String, Object?>{
  'currency_code': 'USD',
  'currency_symbol': r'$',
  'currency_minor_unit': 2,
  'currency_decimal_separator': '.',
  'currency_thousand_separator': ',',
  'currency_prefix': r'$',
  'currency_suffix': '',
};

const product = <String, Object?>{
  'id': 34,
  'name': 'Flag &amp; Pennant &#8217;Pro&#x2019;',
  'slug': 'flag-pennant',
  'variation': '',
  'permalink': 'https://example.com/product/flag-pennant/',
  'sku': 'flag-1',
  'global_unique_id': '',
  'summary': '<p>A flag.</p>',
  'short_description': '<p>A flag.</p>',
  'description': '<p>Long &amp; detailed.</p>',
  'on_sale': false,
  'prices': {
    ...money,
    'price': '1105',
    'regular_price': '1105',
    'sale_price': '',
    'price_range': null,
  },
  'average_rating': '4.50',
  'review_count': 2,
  'images': [
    {'id': 57, 'src': 'https://example.com/a.jpg', 'alt': ''},
  ],
  'has_options': false,
  'is_purchasable': true,
  'is_in_stock': true,
  'is_password_protected': false,
  'low_stock_remaining': null,
  'add_to_cart': {
    'text': 'Add to cart',
    'description': 'Add &ldquo;Flag&rdquo; to your cart',
  },
};

const address = <String, Object?>{
  'first_name': 'Test',
  'last_name': 'Shopper',
  'company': '',
  'address_1': '1 Example Street',
  'address_2': '',
  'city': 'Sample City',
  'state': 'CA',
  'postcode': '90000',
  'country': 'US',
  'phone': '000-0000',
};

const cartItem = <String, Object?>{
  'key': 'a5771bce93e200c36f7cd9dfd0e5deaa',
  'parent_item_key': null,
  'id': 38,
  'quantity': 2,
  'quantity_limits': {
    'minimum': 1,
    'maximum': 9999,
    'multiple_of': 1,
    'editable': true,
  },
  'name': 'Beanie &ndash; Red',
  'images': <Object?>[],
  'variation': [
    {
      'raw_attribute': 'attribute_pa_color',
      'attribute': 'Color',
      'value': 'Red',
    },
  ],
  'item_data': <Object?>[],
  'prices': {...money, 'price': '1800', 'regular_price': '2000'},
  'totals': {...money, 'line_subtotal': '3600', 'line_total': '3600'},
  // PHP sends an empty object as an empty array.
  'extensions': <Object?>[],
};

const cart = <String, Object?>{
  'items': [cartItem],
  'coupons': [
    {
      'code': 'ten',
      'discount_type': 'percent',
      'totals': {...money, 'total_discount': '360'},
    },
  ],
  'fees': <Object?>[],
  'totals': {
    ...money,
    'total_items': '3600',
    'total_shipping': null,
    'total_price': '3240',
    'tax_lines': [
      {'name': 'Tax', 'price': '0', 'rate': '0%'},
    ],
  },
  'shipping_address': address,
  'billing_address': {...address, 'email': 'shopper@example.com'},
  'needs_payment': true,
  'needs_shipping': true,
  'payment_requirements': ['products'],
  'has_calculated_shipping': true,
  'shipping_rates': [
    {
      'package_id': 0,
      'name': 'Shipment 1',
      'destination': address,
      'items': [
        {'key': 'a5771bce', 'name': 'Beanie', 'quantity': 2},
      ],
      'shipping_rates': [
        {
          ...money,
          'rate_id': 'flat_rate:10',
          'name': 'Flat rate',
          'price': '1300',
          'taxes': '130',
          'instance_id': 10,
          'method_id': 'flat_rate',
          'meta_data': [
            {'key': 'Items', 'value': 'Beanie &times; 2'},
          ],
          'selected': true,
        },
      ],
    },
  ],
  'items_count': 2,
  'items_weight': 0,
  'cross_sells': <Object?>[],
  'errors': <Object?>[],
  'payment_methods': ['bacs', 'cod'],
  'extensions': <String, Object?>{},
};

const checkout = <String, Object?>{
  'order_id': 146,
  'status': 'checkout-draft',
  'order_key': 'wc_order_TESTKEY12345',
  'customer_note': '',
  'customer_id': 0,
  'billing_address': address,
  'shipping_address': address,
  'payment_method': '',
  'payment_result': {
    'payment_status': '',
    'payment_details': <Object?>[],
    'redirect_url': '',
  },
};

const order = <String, Object?>{
  'id': 147,
  'status': 'pending',
  'coupons': <Object?>[],
  'shipping_address': address,
  'billing_address': address,
  'items': [cartItem],
  'needs_payment': true,
  'needs_shipping': true,
  'totals': {
    ...money,
    'subtotal': '3600',
    'total_price': '3600',
    'tax_lines': <Object?>[],
  },
  'errors': <Object?>[],
  'payment_requirements': ['products'],
};

const category = <String, Object?>{
  'id': 16,
  'name': 'Clothing &amp; Co',
  'slug': 'clothing',
  'description': '',
  'parent': 0,
  'count': 11,
  'image': null,
  'review_count': 2,
  'permalink': 'https://example.com/product-category/clothing/',
};

const attribute = <String, Object?>{
  'id': 1,
  'name': 'Color',
  'taxonomy': 'pa_color',
  'type': 'select',
  'order': 'menu_order',
  'has_archives': false,
};

const review = <String, Object?>{
  'id': 83,
  'date_created': '2026-01-12T17:42:14',
  'formatted_date_created': 'January 12, 2026',
  'date_created_gmt': '2026-01-12T15:42:14',
  'product_id': 34,
  'product_name': 'Flag',
  'product_permalink': 'https://example.com/product/flag/',
  'product_image': null,
  'reviewer': 'A tester',
  'review': '<p>Good.</p>',
  'rating': 5,
  'verified': true,
  'reviewer_avatar_urls': {'24': 'https://example.com/avatar.png'},
};

const collectionData = <String, Object?>{
  'price_range': {...money, 'min_price': '0', 'max_price': '9000'},
  'attribute_counts': [
    {'term': 22, 'count': 4},
  ],
  'rating_counts': [
    {'rating': 4, 'count': 1},
  ],
  'taxonomy_counts': null,
};

/// Shaped like what ProductSchema returns for a variable product.
const variableProduct = <String, Object?>{
  'id': 90,
  'name': 'Shirt',
  'slug': 'shirt',
  'parent': 0,
  'type': 'variable',
  'has_options': true,
  'prices': {
    ...money,
    'price': '1500',
    'price_range': {'min_amount': '1500', 'max_amount': '2500'},
  },
  'attributes': [
    {
      'id': 1,
      'name': 'Color',
      'taxonomy': 'pa_color',
      'has_variations': true,
      'terms': [
        {'id': 22, 'name': 'Blue', 'slug': 'blue', 'default': true},
        {'id': 23, 'name': 'Red', 'slug': 'red'},
      ],
    },
    {
      'id': 0,
      'name': 'Fit',
      'taxonomy': null,
      'has_variations': true,
      'terms': [
        {'id': 0, 'name': 'Slim', 'slug': 'Slim'},
      ],
    },
  ],
  'variations': [
    {
      'id': 91,
      'attributes': [
        {'name': 'Color', 'value': 'blue'},
        {'name': 'Fit', 'value': null},
      ],
    },
  ],
  'add_to_cart': {
    'text': 'Select options',
    'minimum': 2,
    'maximum': 10,
    'multiple_of': 2,
  },
};
