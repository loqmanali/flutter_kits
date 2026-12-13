// spec: WOO-7
import 'package:material_ui/material_ui.dart';

import '../../../core/callout.dart';
import '../../../core/code_block.dart';
import '../../../core/component_page.dart';
import '../snippets/shopper_snippets.dart';
import 'woo_parts.dart';

/// The shopper page: WooStoreClient over the Store API, which takes no keys.
class WooShopperSection extends StatelessWidget {
  const WooShopperSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentPage(
      title: 'Shopper (Store API)',
      lead:
          'WooStoreClient calls the Store API. It takes no keys: the cart is '
          'identified by the Cart-Token header, which the kit keeps and sends '
          'back, so no cookie and no nonce are needed.',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WooSection(
            title: 'Create the client',
            children: [
              WooParagraph(
                'baseUrl is the site address, subdirectory included. The cart '
                'token lives in memory unless you pass a CartTokenStore.',
              ),
              CodeBlock(kShopperClientSnippet),
              WooParagraph(
                'Implement CartTokenStore with secure storage to keep the cart '
                'across app starts. Call write(null) on sign-out.',
              ),
              CodeBlock(kCartTokenStoreSnippet),
            ],
          ),
          WooSection(
            title: 'Catalog',
            children: [
              WooParagraph(
                'Lists return a WooPage with items, total and totalPages. Names '
                'are decoded from HTML entities; descriptions are left as HTML.',
              ),
              CodeBlock(kShopperCatalogSnippet),
            ],
          ),
          WooSection(
            title: 'Cart',
            children: [
              WooParagraph(
                'Each cart call returns the whole Cart. Quantities are integers.',
              ),
              CodeBlock(kShopperCartSnippet),
              Callout(
                title: 'Await the first cart call',
                tone: CalloutTone.warning,
                child: Text(
                  'While there is no token yet, await one cart call before '
                  'starting others, or each of them opens its own cart.',
                ),
              ),
            ],
          ),
          WooSection(
            title: 'Variable products',
            children: [
              WooParagraph(
                'Product.attributes and Product.variations describe the choice; '
                'prices.priceRange gives the span of prices. The key of a '
                'variation attribute is its taxonomy, or its name when it has '
                'none.',
              ),
              CodeBlock(kShopperVariationSnippet),
            ],
          ),
          WooSection(
            title: 'Checkout and orders',
            children: [
              WooParagraph(
                'placeOrder sends paymentData to the gateway as it is; each '
                'gateway defines its own keys. Money is Money(minorUnits, '
                'currency), never a double. With expectedTotal the kit first '
                'sends the addresses to the cart and places nothing if the total '
                'differs.',
              ),
              CodeBlock(kShopperCheckoutSnippet),
              CodeBlock(kShopperOrderSnippet),
            ],
          ),
          WooSection(
            title: 'Anything else',
            children: [
              WooParagraph(
                'request(method, path) calls an endpoint the kit does not type. '
                'The path is relative to the namespace.',
              ),
              CodeBlock(kShopperRequestSnippet),
            ],
          ),
          WooSection(
            title: 'Limits',
            children: [
              Callout(
                title: 'Web needs exposed headers',
                child: Text(
                  'On the web the store must expose Cart-Token and the X-WP-* '
                  'headers to your origin.',
                ),
              ),
              SizedBox(height: 16),
              WooBullets([
                'Fractional quantities are not supported.',
                'fees, crossSells, errors and itemData are raw maps.',
                'No retry on rate limiting (429).',
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
