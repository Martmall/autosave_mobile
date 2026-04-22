import 'package:intl/intl.dart';

/// Multi-currency, multi-locale formatting helpers.
///
/// Currency comes from the car/booking record on the backend (ISO 4217 code:
/// NGN, USD, EUR, etc). We never assume a currency — the backend owns it.
///
/// Minor units: all monetary amounts cross the wire as ints in the smallest
/// unit of the currency (kobo for NGN, cents for USD, pence for GBP). This
/// avoids float precision bugs in billing. The conversion happens here.
class Formatters {
  Formatters._();

  /// Format a minor-unit integer (kobo, cents) into a display string.
  ///
  /// Examples:
  ///   minor(5500000, 'NGN') → ₦55,000
  ///   minor(9900, 'USD')    → $99.00
  ///   minor(12050, 'EUR')   → €120.50
  static String minor(int minorAmount, String currencyCode,
      {bool compact = false}) {
    final info = _currencyInfo(currencyCode);
    final amount = minorAmount / info.minorDivisor;
    return _formatMajor(amount, info, compact: compact);
  }

  /// Format a major-unit amount (e.g. 55000.00 naira) into a display string.
  static String major(num amount, String currencyCode,
      {bool compact = false}) {
    return _formatMajor(amount, _currencyInfo(currencyCode), compact: compact);
  }

  // Back-compat shims — drop these after the codebase migrates off.
  static String naira(num amount, {bool compact = false}) =>
      major(amount, 'NGN', compact: compact);
  static String kobo(int kobo, {bool compact = false}) =>
      minor(kobo, 'NGN', compact: compact);

  // --- Date + time -----------------------------------------------------------

  static String date(DateTime dt) => DateFormat('MMM d, yyyy').format(dt);
  static String shortDate(DateTime dt) => DateFormat('MMM d').format(dt);
  static String time(DateTime dt) => DateFormat('h:mm a').format(dt);
  static String dateTime(DateTime dt) =>
      DateFormat('MMM d · h:mm a').format(dt);

  static String timeUntil(DateTime target) {
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) return 'expired';
    final minutes = diff.inMinutes;
    if (minutes < 1) return '${diff.inSeconds}s';
    if (minutes < 60) return '${minutes}m';
    return '${diff.inHours}h ${minutes % 60}m';
  }

  // --- Internals -------------------------------------------------------------

  static String _formatMajor(num amount, _CurrencyInfo info,
      {bool compact = false}) {
    if (compact && amount >= 1000) {
      if (amount >= 1000000) {
        return '${info.symbol}${(amount / 1000000).toStringAsFixed(1)}M';
      }
      return '${info.symbol}${(amount / 1000).toStringAsFixed(0)}k';
    }

    return NumberFormat.currency(
      locale: info.locale,
      symbol: info.symbol,
      decimalDigits: info.decimalDigits,
    ).format(amount);
  }

  static _CurrencyInfo _currencyInfo(String code) {
    return _currencies[code.toUpperCase()] ?? _fallback(code);
  }

  static _CurrencyInfo _fallback(String code) =>
      _CurrencyInfo(symbol: '$code ', locale: 'en_US', decimalDigits: 2);

  static const Map<String, _CurrencyInfo> _currencies = {
    'NGN': _CurrencyInfo(symbol: '₦',   locale: 'en_NG', decimalDigits: 0,
                          minorDivisor: 100),
    'USD': _CurrencyInfo(symbol: '\$',  locale: 'en_US', decimalDigits: 2),
    'EUR': _CurrencyInfo(symbol: '€',   locale: 'en_IE', decimalDigits: 2),
    'GBP': _CurrencyInfo(symbol: '£',   locale: 'en_GB', decimalDigits: 2),
    'KES': _CurrencyInfo(symbol: 'KSh ', locale: 'en_KE', decimalDigits: 0,
                          minorDivisor: 100),
    'GHS': _CurrencyInfo(symbol: '₵',   locale: 'en_GH', decimalDigits: 2),
    'ZAR': _CurrencyInfo(symbol: 'R ',  locale: 'en_ZA', decimalDigits: 2),
    'ZMW': _CurrencyInfo(symbol: 'K ',  locale: 'en_ZM', decimalDigits: 2),
    'TZS': _CurrencyInfo(symbol: 'TSh ', locale: 'en_TZ', decimalDigits: 0,
                          minorDivisor: 100),
    'EGP': _CurrencyInfo(symbol: 'E£ ', locale: 'en_EG', decimalDigits: 2),
    'AED': _CurrencyInfo(symbol: 'د.إ ', locale: 'en_AE', decimalDigits: 2),
    'INR': _CurrencyInfo(symbol: '₹',   locale: 'en_IN', decimalDigits: 2),
    'CAD': _CurrencyInfo(symbol: 'C\$ ', locale: 'en_CA', decimalDigits: 2),
    'AUD': _CurrencyInfo(symbol: 'A\$ ', locale: 'en_AU', decimalDigits: 2),
  };
}

class _CurrencyInfo {
  const _CurrencyInfo({
    required this.symbol,
    required this.locale,
    required this.decimalDigits,
    this.minorDivisor = 100,
  });
  final String symbol;
  final String locale;
  final int decimalDigits;
  final int minorDivisor;
}
