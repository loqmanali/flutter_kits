import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminCouponLine implements AdminDraft {
  const AdminCouponLine({this.code, this.metaData})
    : id = null,
      discount = null,
      discountTax = null;

  AdminCouponLine.fromJson(JsonMap json)
    : id = json.optInt('id'),
      code = json.optString('code'),
      metaData = json['meta_data'] == null
          ? null
          : json.list('meta_data', AdminMeta.fromJson),
      discount = json.optString('discount'),
      discountTax = json.optString('discount_tax');

  final String? code;
  final List<AdminMeta>? metaData;

  // Read-only: never sent. The server refuses a coupon line that has an id.
  final int? id;
  final String? discount;
  final String? discountTax;

  @override
  Map<String, Object?> toJson() => {
    'code': ?code,
    'meta_data': ?draftListJson(metaData),
  };
}
