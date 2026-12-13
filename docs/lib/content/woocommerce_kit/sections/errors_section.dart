// spec: WOO-7
import 'package:material_ui/material_ui.dart';

import '../../../core/code_block.dart';
import '../../../core/component_page.dart';
import '../snippets/errors_snippets.dart';
import 'woo_parts.dart';

/// The errors page: every failure is one sealed WooException.
class WooErrorsSection extends StatelessWidget {
  const WooErrorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ComponentPage(
      title: 'Errors',
      lead:
          'Every failure of the kit is one sealed WooException, so a switch '
          'over its subtypes is exhaustive. No cart token, order key, password, '
          'payment data or app header ever appears in its message, code or '
          'toString.',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WooSection(
            title: 'Catch by type',
            children: [
              WooParagraph(
                'Catch the subtypes you handle, then the base class for the rest.',
              ),
              CodeBlock(kErrorsCatchSnippet),
            ],
          ),
          WooSection(
            title: 'Exhaustive switch',
            children: [CodeBlock(kErrorsSwitchSnippet)],
          ),
          WooSection(
            title: 'The subtypes',
            children: [
              WooBullets([
                'WooNetworkException: no answer (offline, DNS, TLS or a timeout). '
                    'timedOut tells a timeout apart.',
                'WooAuthException: 401 or 403.',
                'WooNotFoundException: 404.',
                'WooValidationException: 400. params says what was wrong with '
                    'each parameter.',
                'WooConflictException: 409. The cart changed, or the confirmed '
                    'total no longer matches. data carries the current cart; the '
                    'cart getter reads it.',
                'WooServerException: 5xx.',
                'WooRequestException: any other non-success status, such as 405 '
                    'or 429.',
                'WooUnreadableResponseException: the answer was not the JSON '
                    'expected.',
              ]),
            ],
          ),
          WooSection(
            title: 'Fields',
            children: [
              WooParagraph(
                'message is the server\'s text with entities decoded, or a '
                'description of the failure. statusCode is null when there was no '
                'answer. code is the server\'s error code, such as '
                'woocommerce_rest_cart_invalid_key.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
