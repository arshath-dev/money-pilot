import 'currency_formatter.dart';

class PrivacyFormatter {
  static String formatAmount({required double amount, required bool privacyMode}) {
    if (privacyMode) return '****';
    return CurrencyFormatter.format(amount);
  }
}
