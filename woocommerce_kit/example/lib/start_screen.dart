// spec: WOO-7, WOO-12
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/store.dart';
import 'package:woocommerce_kit_example/admin/admin_login_screen.dart';
import 'package:woocommerce_kit_example/shared/dio_provider.dart';
import 'package:woocommerce_kit_example/shared/fields_form.dart';
import 'package:woocommerce_kit_example/shop/cart_token_store.dart';
import 'package:woocommerce_kit_example/shop/product_list_screen.dart';

/// `flutter run --dart-define=WOO_BASE_URL=https://your-store.example`
const defaultStoreUrl = String.fromEnvironment(
  'WOO_BASE_URL',
  defaultValue: 'https://example.com',
);

class StartScreen extends ConsumerWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('woocommerce_kit example')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          FieldsForm(
            fields: const [
              Field(
                'url',
                'Store address',
                initial: defaultStoreUrl,
                keyboard: TextInputType.url,
              ),
            ],
            submitLabel: 'Open shop',
            onSubmit: (values) async => _openShop(context, ref, values['url']!),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AdminLoginScreen()),
            ),
            child: const Text('Store owner: admin'),
          ),
        ],
      ),
    ),
  );

  void _openShop(BuildContext context, WidgetRef ref, String url) {
    final WooStoreClient store;
    try {
      // One client per store: it owns the cart token.
      store = WooStoreClient(
        baseUrl: url,
        cartTokens: ExampleCartTokenStore(ref.read(savedTokensProvider), url),
        dio: ref.read(dioProvider),
      );
    } on ArgumentError {
      _badAddress(context);
      return;
    } on FormatException {
      _badAddress(context);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProductListScreen(store: store)),
    );
  }

  void _badAddress(BuildContext context) => ScaffoldMessenger.of(context)
      .showSnackBar(
        const SnackBar(
          content: Text('Enter an address like https://example.com'),
        ),
      );
}
