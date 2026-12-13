import 'package:woocommerce_kit/src/admin/models/admin_draft.dart';
import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';

/// [password] is write-only.
class AdminCustomerDraft implements AdminDraft {
  const AdminCustomerDraft({
    this.email,
    this.firstName,
    this.lastName,
    this.username,
    this.billing,
    this.shipping,
    this.metaData,
    this.password,
  });

  final String? email;
  final String? firstName;
  final String? lastName;
  final String? username;
  final WooAddress? billing;
  final WooAddress? shipping;
  final List<AdminMeta>? metaData;
  final String? password;

  @override
  Map<String, Object?> toJson() => {
    'email': ?email,
    'first_name': ?firstName,
    'last_name': ?lastName,
    'username': ?username,
    if (billing != null) 'billing': billing!.toJson(),
    if (shipping != null) 'shipping': shipping!.toJson(),
    'meta_data': ?draftListJson(metaData),
    'password': ?password,
  };
}
