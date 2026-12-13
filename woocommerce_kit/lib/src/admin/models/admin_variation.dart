import 'package:woocommerce_kit/src/admin/models/admin_image.dart';
import 'package:woocommerce_kit/src/admin/models/admin_product_values.dart';
import 'package:woocommerce_kit/src/admin/models/admin_sellable.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminVariation extends AdminSellable {
  AdminVariation.fromJson(super.json)
    : image = json.object('image', AdminImage.fromJson),
      attributes = json.list('attributes', AdminAttributeOption.fromJson),
      super.fromJson();

  final AdminImage? image;
  final List<AdminAttributeOption> attributes;
}
