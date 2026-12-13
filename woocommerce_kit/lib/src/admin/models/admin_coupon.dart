import 'package:woocommerce_kit/src/admin/models/admin_json.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';

class AdminCoupon {
  AdminCoupon.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      code = json.text('code'),
      amount = json.string('amount'),
      discountType = json.string('discount_type'),
      description = json.text('description'),
      dateExpires = json.optString('date_expires'),
      dateExpiresGmt = json.optString('date_expires_gmt'),
      individualUse = json.flag('individual_use'),
      productIds = json.ints('product_ids'),
      excludedProductIds = json.ints('excluded_product_ids'),
      usageLimit = json.optInt('usage_limit'),
      usageLimitPerUser = json.optInt('usage_limit_per_user'),
      limitUsageToXItems = json.optInt('limit_usage_to_x_items'),
      freeShipping = json.flag('free_shipping'),
      productCategories = json.ints('product_categories'),
      excludedProductCategories = json.ints('excluded_product_categories'),
      excludeSaleItems = json.flag('exclude_sale_items'),
      minimumAmount = json.string('minimum_amount'),
      maximumAmount = json.string('maximum_amount'),
      emailRestrictions = json.strings('email_restrictions'),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      dateModified = json.optString('date_modified'),
      dateModifiedGmt = json.optString('date_modified_gmt'),
      usageCount = json.optInt('usage_count'),
      usedBy = json.strings('used_by'),
      raw = json;

  final int id;
  final String code;
  final String amount;
  final String discountType;
  final String description;
  final String? dateExpires;
  final String? dateExpiresGmt;
  final bool individualUse;
  final List<int> productIds;
  final List<int> excludedProductIds;
  final int? usageLimit;
  final int? usageLimitPerUser;
  final int? limitUsageToXItems;
  final bool freeShipping;
  final List<int> productCategories;
  final List<int> excludedProductCategories;
  final bool excludeSaleItems;
  final String minimumAmount;
  final String maximumAmount;
  final List<String> emailRestrictions;
  final List<AdminMeta> metaData;
  final String? dateCreated;
  final String? dateCreatedGmt;
  final String? dateModified;
  final String? dateModifiedGmt;
  final int? usageCount;
  final List<String> usedBy;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
