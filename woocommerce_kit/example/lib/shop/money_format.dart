// spec: WOO-7, WOO-14
import 'package:woocommerce_kit/store.dart';

/// Writes an amount the way the store does, without going through a `double`.
String formatMoney(Money? money) {
  if (money == null) return '—';
  final currency = money.currency;
  final digits = money.minorUnits.abs().toString().padLeft(
    currency.minorUnit + 1,
    '0',
  );
  final split = digits.length - currency.minorUnit;
  final whole = digits
      .substring(0, split)
      .replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+$)'),
        (_) => currency.thousandSeparator,
      );
  final fraction = currency.minorUnit == 0
      ? ''
      : '${currency.decimalSeparator}${digits.substring(split)}';
  final sign = money.minorUnits < 0 ? '-' : '';
  return '$sign${currency.prefix}$whole$fraction${currency.suffix}';
}

/// A variable product has a range of prices until a variation is chosen.
String formatPrice(ProductPrices? prices) {
  final range = prices?.priceRange;
  return range == null
      ? formatMoney(prices?.price)
      : '${formatMoney(range.min)} – ${formatMoney(range.max)}';
}
