import 'package:intl/intl.dart';

class CurrencyFormatter {
  static bool isPrivacyModeEnabled = false;

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String format(double amount) {
    if (isPrivacyModeEnabled) return '****';
    return _inrFormat.format(amount);
  }
}
