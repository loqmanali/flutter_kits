// spec: WOO-7, WOO-20
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:woocommerce_kit/admin.dart';
import 'package:woocommerce_kit_example/admin/admin_home_screen.dart';
import 'package:woocommerce_kit_example/admin/owner_warning.dart';
import 'package:woocommerce_kit_example/shared/dio_provider.dart';
import 'package:woocommerce_kit_example/shared/fields_form.dart';
import 'package:woocommerce_kit_example/start_screen.dart';

/// The keys are typed at run time and kept in memory only, inside the client.
/// Never put them in the source or in a `--dart-define`: both end up readable in
/// the built app. A real owner app keeps them in secure storage.
class AdminLoginScreen extends ConsumerWidget {
  const AdminLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Admin')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const OwnerWarning(),
          FieldsForm(
            fields: const [
              Field(
                'url',
                'Store address (https)',
                initial: defaultStoreUrl,
                keyboard: TextInputType.url,
              ),
              Field('key', 'Consumer key', secret: true),
              Field('secret', 'Consumer secret', secret: true),
            ],
            submitLabel: 'Connect',
            onSubmit: (values) async => _connect(context, ref, values),
          ),
        ],
      ),
    ),
  );

  void _connect(
    BuildContext context,
    WidgetRef ref,
    Map<String, String> values,
  ) {
    final WooAdminClient admin;
    try {
      admin = WooAdminClient(
        baseUrl: values['url']!,
        consumerKey: values['key']!,
        consumerSecret: values['secret']!,
        dio: ref.read(dioProvider),
      );
    } on ArgumentError catch (error) {
      // Plain http is refused. The kit leaves the address out of the message.
      _refuse(context, '${error.message}');
      return;
    } on FormatException {
      _refuse(context, 'Enter an address like https://example.com');
      return;
    }
    // Replaced, so the typed keys leave the screen with it.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => AdminHomeScreen(admin: admin)),
    );
  }

  void _refuse(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
}
