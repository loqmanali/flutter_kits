import 'package:woocommerce_kit/src/core/json_read.dart';

/// A billing or shipping address. When sent, only the fields that are not null
/// are included. The Store API sends the fields entity-encoded; they are read
/// decoded. [email] belongs to billing addresses.
class WooAddress {
  const WooAddress({
    this.firstName,
    this.lastName,
    this.company,
    this.address1,
    this.address2,
    this.city,
    this.state,
    this.postcode,
    this.country,
    this.email,
    this.phone,
  });

  WooAddress.fromJson(JsonMap json)
    : firstName = json.optText('first_name'),
      lastName = json.optText('last_name'),
      company = json.optText('company'),
      address1 = json.optText('address_1'),
      address2 = json.optText('address_2'),
      city = json.optText('city'),
      state = json.optText('state'),
      postcode = json.optText('postcode'),
      country = json.optText('country'),
      email = json.optText('email'),
      phone = json.optText('phone');

  final String? firstName;
  final String? lastName;
  final String? company;
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? postcode;
  final String? country;
  final String? email;
  final String? phone;

  Map<String, Object?> toJson() => {
    'first_name': ?firstName,
    'last_name': ?lastName,
    'company': ?company,
    'address_1': ?address1,
    'address_2': ?address2,
    'city': ?city,
    'state': ?state,
    'postcode': ?postcode,
    'country': ?country,
    'email': ?email,
    'phone': ?phone,
  };
}
