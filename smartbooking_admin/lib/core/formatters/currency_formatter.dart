import 'package:intl/intl.dart';

/// Formats monetary amounts as `0.00 KM` across the admin app.
class CurrencyFormatter {
  CurrencyFormatter._();

  static const String currencyCode = 'KM';

  static final NumberFormat _amountFormat = NumberFormat('#,##0.00');

  static String format(num amount, {String? currency}) {
    final code = currency ?? currencyCode;
    return '${_amountFormat.format(amount)} $code';
  }

  static String formatNullable(num? amount, {String? currency}) {
    if (amount == null) {
      return 'N/A';
    }
    return format(amount, currency: currency);
  }
}
