import 'package:woocommerce_kit/src/core/json_read.dart';

class ProductImage {
  ProductImage.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      src = json.string('src'),
      thumbnail = json.string('thumbnail'),
      srcset = json.string('srcset'),
      sizes = json.string('sizes'),
      name = json.text('name'),
      alt = json.text('alt');

  final int id;
  final String src;
  final String thumbnail;
  final String srcset;
  final String sizes;
  final String name;
  final String alt;
}
