import 'package:dio/dio.dart';
import 'package:woocommerce_kit/admin.dart';

import 'fake_store.dart';

const consumerKey = 'ck_test_key_0000';
const consumerSecret = 'cs_test_secret_0000';

/// The recording adapter of [FakeStore], with an admin client on it.
class FakeAdmin extends FakeStore {
  WooAdminClient admin({
    String baseUrl = 'https://example.com',
    bool allowInsecure = false,
  }) => WooAdminClient(
    baseUrl: baseUrl,
    consumerKey: consumerKey,
    consumerSecret: consumerSecret,
    allowInsecure: allowInsecure,
    dio: Dio()..httpClientAdapter = this,
  );

  String get adminPath => last.uri.path.split('/wc/v3/').last;
}
