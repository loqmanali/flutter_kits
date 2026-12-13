// spec: WOO-14
import 'package:woocommerce_kit/src/core/json_read.dart';

/// How the store writes its currency (the `currency_*` fields).
class Currency {
  const Currency({
    required this.code,
    required this.minorUnit,
    this.symbol = '',
    this.decimalSeparator = '.',
    this.thousandSeparator = ',',
    this.prefix = '',
    this.suffix = '',
  });

  factory Currency.fromJson(JsonMap json) => Currency(
    code: json.string('currency_code'),
    minorUnit: json.reqInt('currency_minor_unit'),
    symbol: json.text('currency_symbol'),
    decimalSeparator: json.text('currency_decimal_separator'),
    thousandSeparator: json.text('currency_thousand_separator'),
    prefix: json.text('currency_prefix'),
    suffix: json.text('currency_suffix'),
  );

  final String code;

  /// Decimal places: the amount is `minorUnits / 10^minorUnit`.
  final int minorUnit;
  final String symbol;
  final String decimalSeparator;
  final String thousandSeparator;
  final String prefix;
  final String suffix;
}

/// An amount as the API sends it: an integer in the currency's minor units.
class Money {
  const Money(this.minorUnits, this.currency);

  final int minorUnits;
  final Currency currency;

  /// The amount at [key], or null when the API sends none.
  static Money? read(JsonMap json, String key, Currency currency) {
    final value = json.optInt(key);
    return value == null ? null : Money(value, currency);
  }

  @override
  String toString() => '$minorUnits ${currency.code} minor units';
}
