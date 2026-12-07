import 'package:intl/intl.dart';

import '../currency/currency_catalog.dart';

/// Formats money in the app's currency. The currency and privacy mode are
/// set from the saved settings (see app.dart and AppSettingsNotifier).
class CurrencyFormatter {
  static bool isPrivacyModeEnabled = false;

  static String _currencyCode = 'INR';
  static NumberFormat _format = _buildFormat('INR');
  static final Map<String, NumberFormat> _otherFormats = {};

  /// The app's currency, e.g. 'INR' or 'USD'.
  static String get currencyCode => _currencyCode;

  /// The symbol of the app's currency, e.g. '₹' or '\$'.
  static String get symbol => currencySymbolOf(_currencyCode);

  /// Digits after the decimal point for the app's currency.
  static int get decimalDigits => decimalDigitsOf(_currencyCode);

  static void setCurrency(String code) {
    final normalized = code.toUpperCase();
    if (normalized == _currencyCode) return;
    _currencyCode = normalized;
    _format = _buildFormat(normalized);
    _otherFormats.clear(); // they depend on the app currency's symbol
  }

  /// An amount in the app's currency, e.g. ₹1,20,000 or \$1,200.50.
  static String format(double amount) {
    if (isPrivacyModeEnabled) return '****';
    return _format.format(amount);
  }

  /// An amount in another currency, such as what a transaction was entered
  /// in before the app's currency changed. Uses the code instead of the
  /// symbol when the symbol alone would look like the app's currency.
  static String formatIn(String code, double amount) {
    if (isPrivacyModeEnabled) return '****';
    final normalized = code.toUpperCase();
    if (normalized == _currencyCode) return _format.format(amount);
    final format = _otherFormats.putIfAbsent(normalized, () {
      final sameSymbol = currencySymbolOf(normalized) == symbol;
      return _buildFormat(normalized, symbolOverride: sameSymbol ? '$normalized$_nbsp' : null);
    });
    return format.format(amount);
  }

  static final Map<String, NumberFormat> _numberFormats = {};

  /// An amount split into its symbol and its digits, e.g. ('AED', '1,250.00'),
  /// so the two can be drawn at different sizes. The digits are always
  /// positive; the caller shows any sign. Ignores privacy mode.
  static ({String symbol, String number}) parts(double amount, {String? code}) {
    final normalized = (code ?? _currencyCode).toUpperCase();
    final digits = _numberFormats.putIfAbsent(
      normalized,
      () => NumberFormat.currency(
        locale: normalized == 'INR' ? 'en_IN' : 'en_US',
        symbol: '',
        decimalDigits: decimalDigitsOf(normalized),
      ),
    );
    var sign = currencySymbolOf(normalized);
    // Another currency whose symbol matches the app's ($ for USD vs CAD):
    // show the code so the two can't be confused.
    if (normalized != _currencyCode && sign == symbol) sign = normalized;
    return (symbol: sign, number: digits.format(amount.abs()).trim());
  }

  /// A converter result: always shown (privacy mode hides saved data only)
  /// and with minor units, rupees included.
  static String formatExact(String code, double amount) {
    final normalized = code.toUpperCase();
    return NumberFormat.currency(
      locale: normalized == 'INR' ? 'en_IN' : 'en_US',
      symbol: _displaySymbol(normalized),
      decimalDigits: normalized == 'INR' ? 2 : decimalDigitsOf(normalized),
    ).format(amount);
  }

  /// Rupees keep the app's long-standing whole-number display; other
  /// currencies use their usual minor units (cents: 2, yen: 0, dinar: 3).
  static int decimalDigitsOf(String code) {
    if (code.toUpperCase() == 'INR') return 0;
    try {
      return NumberFormat.simpleCurrency(locale: 'en_US', name: code.toUpperCase()).decimalDigits ?? 2;
    } catch (_) {
      return 2;
    }
  }

  static NumberFormat _buildFormat(String code, {String? symbolOverride}) {
    return NumberFormat.currency(
      // Indian digit grouping (1,20,000) for rupees, international otherwise.
      locale: code == 'INR' ? 'en_IN' : 'en_US',
      symbol: symbolOverride ?? _displaySymbol(code),
      decimalDigits: decimalDigitsOf(code),
    );
  }

  /// A no-break space, so a symbol never wraps away from its number.
  static final _nbsp = String.fromCharCode(0xA0);

  static final _endsInLetter = RegExp(r'[\p{L}.]$', unicode: true);

  /// A symbol written in letters (AED, kr, Rs) gets a space before the number.
  static String _displaySymbol(String code) {
    final symbol = currencySymbolOf(code);
    return _endsInLetter.hasMatch(symbol) ? '$symbol$_nbsp' : symbol;
  }
}
