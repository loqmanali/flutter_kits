# woocommerce_kit spec

Approved by the owner on 2026-12-13: a WooCommerce kit replacing commerce_kit, for
both shopper apps and store-owner apps.

## Shape

- **WOO-1** Package `woocommerce_kit`: pure Dart (no Flutter dependency), only runtime
  dependency `dio`. `publish_to: "none"`, version `0.1.0-dev`.
- **WOO-2** Two separate entry points, `store.dart` (shopper) and `admin.dart`
  (owner/server). `store.dart` exports nothing that takes a consumer key or secret.
- **WOO-3** Every failure is one typed `WooException` family: network/timeout,
  auth (401/403), not found, validation (400, with the server's `code`, `message`,
  `data.params`), server (5xx), unreadable response. No credential, cart token or
  order key in any exception text.
- **WOO-4** Each client has a generic `request` method for endpoints that are not typed yet.
- **WOO-5** Lists return items plus `total` and `totalPages` from `X-WP-Total` /
  `X-WP-TotalPages`.

## Standards (owner, 2026-12-13)

- **WOO-6** Each resource is written from its own official doc page, and its API file
  carries that page's URL. A field or parameter the page does not list is not added. Where a page
  leaves out fields the API returns, WooCommerce's own schema source (the
  `woocommerce/woocommerce` repo) is the reference, and its URL is cited the same way.
- **WOO-7** The repo's own standards and tooling: the kit layout and lints, the code
  guard, offline tests, and, when both parts are done, the CLI catalog
  (`flutter_kits_cli/tool/sync_catalog.dart`) and the docs site.

## Store API (`/wp-json/wc/store/v1`, no keys)

- **WOO-10** Catalog: products (list with filters, sort, paging; by id or slug),
  categories, tags, brands, attributes and terms, reviews, collection data.
- **WOO-11** Cart: get, add, update quantity, remove, apply/remove coupon,
  update customer addresses, select shipping rate.
- **WOO-12** The cart survives without cookies: the `Cart-Token` response header is kept
  and sent back. Storage is an interface the app implements; in-memory default.
- **WOO-13** Checkout: get draft, place order, pay for an existing order, read an order
  (order key + billing email for guests).
- **WOO-14** Money keeps the API's minor units (integer + currency info); never a `double`.
- **WOO-15** The app can attach its own headers per request (for a future login plugin).

## Admin API (`/wp-json/wc/v3`, keys)

Written from the official docs; no code is taken from another WooCommerce package
(owner, 2026-12-13).

- **WOO-20** Keys sent as HTTP Basic over HTTPS; a plain `http` base URL is refused
  unless explicitly allowed (local development).
- **WOO-21** First: products (with variations), orders (with notes and refunds),
  customers, coupons — list/get/create/update/delete and batch.
- **WOO-22** Later: the remaining `wc/v3` resources.

## Out of scope for now

Shopper login and order history (need a WordPress plugin), webhooks receiving, UI widgets.
