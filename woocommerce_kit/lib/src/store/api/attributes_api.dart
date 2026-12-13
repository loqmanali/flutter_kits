// spec: WOO-10, WOO-6
import 'package:woocommerce_kit/src/core/page.dart';
import 'package:woocommerce_kit/src/store/models/attribute.dart';
import 'package:woocommerce_kit/src/store/store_client.dart';

/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-attributes.md
extension AttributesApi on WooStoreClient {
  Future<WooPage<ProductAttribute>> attributes() =>
      fetchPage('products/attributes', ProductAttribute.fromJson);

  Future<ProductAttribute> attribute(int id) =>
      fetch('products/attributes/$id', ProductAttribute.fromJson);
}
