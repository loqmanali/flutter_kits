// spec: WOO-7
/// Copyable snippets for the woocommerce_kit overview page.
library;

const String kWooInstallSnippet = r'''dependencies:
  woocommerce_kit:
    git:
      url: https://github.com/loqmanali/flutter_kits.git
      path: woocommerce_kit
      ref: <tag or commit> # v4.0.0 does not contain the kit yet
''';

const String kWooImportsSnippet = r'''// Shopper app: the Store API, no keys.
import 'package:woocommerce_kit/store.dart';

// Store owner or server only: the admin API, keys required.
import 'package:woocommerce_kit/admin.dart';
''';
