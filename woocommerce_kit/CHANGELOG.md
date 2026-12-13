# Changelog

## 0.1.0-dev

- Store API client (`store.dart`): catalog, cart kept by `Cart-Token`, checkout
  and order reading, generic `request`, typed `WooException` family, paging
  totals, money in minor units.
- Admin client (`admin.dart`, `wc/v3`): products and variations, orders with
  notes and refunds, customers and coupons, with batches. HTTP Basic keys, plain
  http refused unless `allowInsecure`.
