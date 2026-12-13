// spec: WOO-7
import 'package:material_ui/material_ui.dart';

import '../../../core/callout.dart';
import '../../../core/code_block.dart';
import '../../../core/component_page.dart';
import '../snippets/admin_snippets.dart';
import 'woo_parts.dart';

/// The admin page: WooAdminClient over the wc/v3 REST API, with keys.
class WooAdminSection extends StatelessWidget {
  const WooAdminSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentPage(
      title: 'Admin (wc/v3)',
      lead:
          'WooAdminClient calls the admin REST API with a consumer key and '
          'secret, sent as HTTP Basic. Run it on a server or in the store '
          'owner\'s own app.',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Callout(
            title: 'Never in a shopper app',
            tone: CalloutTone.warning,
            child: Text(
              'The keys can read and change the whole store. A shopper app must '
              'never hold them. Plain http is refused unless allowInsecure is '
              'true, which is for local development only: the keys then travel '
              'unencrypted.',
            ),
          ),
          SizedBox(height: 16),
          Callout(
            title: 'Not yet tried against a real store',
            child: Text(
              'Nothing in this admin client has been tried against a real store.',
            ),
          ),
          SizedBox(height: 32),
          WooSection(
            title: 'Create the client',
            children: [CodeBlock(kAdminClientSnippet)],
          ),
          WooSection(
            title: 'Orders',
            children: [
              WooParagraph(
                'Queries take typed filters. Drafts send only the fields they '
                'set, so an update leaves the rest alone.',
              ),
              CodeBlock(kAdminOrdersSnippet),
            ],
          ),
          WooSection(
            title: 'Products and batches',
            children: [
              WooParagraph(
                'Delete moves products, orders and coupons to the trash unless '
                'force is true. Other resources are removed for good, and so are '
                'batch deletions. A batch takes up to 100 objects and succeeds '
                'even when some items fail: check its errors.',
              ),
              CodeBlock(kAdminProductsSnippet),
            ],
          ),
          WooSection(
            title: 'Refunds, raw data and other calls',
            children: [
              CodeBlock(kAdminRefundSnippet),
              CodeBlock(kAdminRawSnippet),
            ],
          ),
          WooSection(
            title: 'Rules of the models',
            children: [
              WooBullets([
                'Prices are the store\'s decimal strings, never a double.',
                'Dates are the strings sent; each has a _gmt twin.',
                'Every resource model keeps raw, the whole object as sent.',
                'Resources: products, variations, orders, order notes, refunds, '
                    'customers and coupons. Order actions, refund preview, product '
                    'duplication and customer downloads are not typed: use request.',
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
