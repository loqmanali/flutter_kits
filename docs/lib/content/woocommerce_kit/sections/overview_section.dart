// spec: WOO-7
import 'package:material_ui/material_ui.dart';

import '../../../core/callout.dart';
import '../../../core/code_block.dart';
import '../../../core/component_page.dart';
import '../snippets/overview_snippets.dart';
import 'woo_parts.dart';

/// The woocommerce_kit landing page: what it is, install, the two entry points.
class WooKitOverview extends StatelessWidget {
  const WooKitOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentPage(
      title: 'woocommerce_kit',
      lead:
          'A pure-Dart WooCommerce client with no Flutter import. The Store '
          'API serves shopper apps and needs no keys. The admin REST API (wc/v3) '
          'serves the store owner or a server and needs a consumer key and secret.',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Callout(
            title: 'Admin keys never ship in a shopper app',
            tone: CalloutTone.warning,
            child: Text(
              'The consumer key and secret can read and change the whole store. '
              'Keep them on a server or in the store owner\'s own app, loaded '
              'from secure configuration.',
            ),
          ),
          SizedBox(height: 16),
          Callout(
            title: 'Pre-release',
            child: Text(
              'Tried only against a local test store (WooCommerce 10.6.1, '
              'WordPress 7.1.4, no online gateway). It is 0.1.0-dev: the API '
              'may change.',
            ),
          ),
          SizedBox(height: 32),
          WooSection(
            title: 'Install',
            children: [
              WooParagraph(
                'Pin a git ref. v4.0.0 does not contain the kit, so use a tag '
                'or commit that does.',
              ),
              CodeBlock(kWooInstallSnippet, language: 'yaml'),
            ],
          ),
          WooSection(
            title: 'Two entry points',
            children: [
              WooBullets([
                'store.dart: WooStoreClient for shopper apps. No keys.',
                'admin.dart: WooAdminClient for the store owner or a server.',
              ]),
              CodeBlock(kWooImportsSnippet),
            ],
          ),
          WooSection(
            title: 'What it covers',
            children: [
              WooBullets([
                'Catalog: products, categories, tags, brands, attributes, '
                    'reviews and collection data.',
                'Cart kept by the Cart-Token header: no cookie and no nonce.',
                'Checkout, orders and payment.',
                'Admin: products, variations, orders, refunds, order notes, '
                    'customers and coupons, with batch operations.',
                'Money is Money(minorUnits, currency), never a double.',
                'Errors: one sealed WooException. See the Errors page.',
              ]),
              WooParagraph(
                'The only dependency is dio. The kit has no Flutter import and '
                'runs in a console or on a server.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
