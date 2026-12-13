import 'package:woocommerce_kit/src/admin/models/admin_meta.dart';
import 'package:woocommerce_kit/src/core/json_read.dart';
import 'package:woocommerce_kit/src/store/models/address.dart';

class AdminCustomer {
  AdminCustomer.fromJson(JsonMap json)
    : id = json.reqInt('id'),
      email = json.string('email'),
      firstName = json.text('first_name'),
      lastName = json.text('last_name'),
      username = json.string('username'),
      billing = json.object('billing', WooAddress.fromJson),
      shipping = json.object('shipping', WooAddress.fromJson),
      metaData = json.list('meta_data', AdminMeta.fromJson),
      dateCreated = json.optString('date_created'),
      dateCreatedGmt = json.optString('date_created_gmt'),
      dateModified = json.optString('date_modified'),
      dateModifiedGmt = json.optString('date_modified_gmt'),
      role = json.string('role'),
      isPayingCustomer = json.flag('is_paying_customer'),
      avatarUrl = json.string('avatar_url'),
      raw = json;

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String username;
  final WooAddress? billing;
  final WooAddress? shipping;
  final List<AdminMeta> metaData;
  final String? dateCreated;
  final String? dateCreatedGmt;
  final String? dateModified;
  final String? dateModifiedGmt;
  final String role;
  final bool isPayingCustomer;
  final String avatarUrl;

  /// The object as sent, for anything not typed.
  final JsonMap raw;
}
