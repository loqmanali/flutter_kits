# Changelog

## 0.1.0-dev

- Store API client (`store.dart`): catalog, cart kept by `Cart-Token`, checkout
  and order reading, generic `request`, typed `WooException` family, paging
  totals, money in minor units.
- Admin client (`admin.dart`, `wc/v3`): products and variations, orders with
  notes and refunds, customers and coupons, with batches. HTTP Basic keys, plain
  http refused unless `allowInsecure`.
- A Flutter example app in `example/` (shop and owner screen) replaces the
  console example.
- Tried against a local WooCommerce 10.6.1 (WordPress 7.1.4) store, and fixed:
  a first or expired-token cart write failed with 401; `expectedTotal` was not
  enforced; reading an order with item data (any variation) failed; a refused
  variation batch deletion made the whole answer unreadable; non-Latin slugs
  threw; addresses, customer notes and admin term names kept HTML entities;
  fee and shipping lines could not be removed; a read coupon line could not be
  sent back.
