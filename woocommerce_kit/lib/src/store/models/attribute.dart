import 'package:woocommerce_kit/src/core/json_read.dart';

/// Fields of
/// https://github.com/woocommerce/woocommerce/blob/trunk/docs/apis/store-api/resources-endpoints/product-attributes.md
class ProductAttribute {
  ProductAttribute.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      name = json.text('name'),
      taxonomy = json.string('taxonomy'),
      type = json.string('type'),
      order = json.string('order'),
      hasArchives = json.flag('has_archives');

  final int id;
  final String name;
  final String taxonomy;
  final String type;
  final String order;
  final bool hasArchives;
}
