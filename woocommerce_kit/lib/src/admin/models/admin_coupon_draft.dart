import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';

class AdminCouponDraft implements AdminDraft {
  const AdminCouponDraft({
    this.code,
    this.amount,
    this.discountType,
    this.description,
    this.dateExpires,
    this.dateExpiresGmt,
    this.individualUse,
    this.productIds,
    this.excludedProductIds,
    this.usageLimit,
    this.usageLimitPerUser,
    this.limitUsageToXItems,
    this.freeShipping,
    this.productCategories,
    this.excludedProductCategories,
    this.excludeSaleItems,
    this.minimumAmount,
    this.maximumAmount,
    this.emailRestrictions,
    this.metaData,
  });

  final String? code;
  final String? amount;
  final String? discountType;
  final String? description;
  final String? dateExpires;
  final String? dateExpiresGmt;
  final bool? individualUse;
  final List<int>? productIds;
  final List<int>? excludedProductIds;
  final int? usageLimit;
  final int? usageLimitPerUser;
  final int? limitUsageToXItems;
  final bool? freeShipping;
  final List<int>? productCategories;
  final List<int>? excludedProductCategories;
  final bool? excludeSaleItems;
  final String? minimumAmount;
  final String? maximumAmount;
  final List<String>? emailRestrictions;
  final List<AdminMeta>? metaData;

  @override
  Map<String, Object?> toJson() => {
    'code': ?code,
    'amount': ?amount,
    'discount_type': ?discountType,
    'description': ?description,
    'date_expires': ?dateExpires,
    'date_expires_gmt': ?dateExpiresGmt,
    'individual_use': ?individualUse,
    'product_ids': ?productIds,
    'excluded_product_ids': ?excludedProductIds,
    'usage_limit': ?usageLimit,
    'usage_limit_per_user': ?usageLimitPerUser,
    'limit_usage_to_x_items': ?limitUsageToXItems,
    'free_shipping': ?freeShipping,
    'product_categories': ?productCategories,
    'excluded_product_categories': ?excludedProductCategories,
    'exclude_sale_items': ?excludeSaleItems,
    'minimum_amount': ?minimumAmount,
    'maximum_amount': ?maximumAmount,
    'email_restrictions': ?emailRestrictions,
    'meta_data': ?draftListJson(metaData),
  };
}
