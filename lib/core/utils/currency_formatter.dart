/// Dual-currency formatting utilities for USD ($) and KHR (៛).
/// Standard fixed rate: $1 = 4,100 ៛.
abstract final class CurrencyFormatter {
  static const double exchangeRate = 4100.0;

  static double usdToKhr(double usd) => usd * exchangeRate;

  static double khrToUsd(double khr) => khr / exchangeRate;

  /// Formats a USD value like `$1,250.00` or `$12.50`.
  static String formatUsd(double amount, {int decimals = 2}) {
    final negative = amount < 0;
    final absVal = amount.abs();
    final fixed = absVal.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = _addCommas(parts[0]);
    final formatted = decimals > 0 ? '\$$intPart.${parts[1]}' : '\$$intPart';
    return negative ? '-$formatted' : formatted;
  }

  /// Formats a KHR value from a USD amount at $1 = 4,100 ៛, e.g. `51,250 ៛`.
  static String formatKhrFromUsd(double usdAmount) {
    return formatKhr(usdToKhr(usdAmount));
  }

  /// Formats a KHR amount rounded to nearest 100 or integer, e.g. `51,250 ៛`.
  static String formatKhr(double khrAmount) {
    final negative = khrAmount < 0;
    final rounded = khrAmount.abs().round();
    final formatted = '${_addCommas(rounded.toString())} ៛';
    return negative ? '-$formatted' : formatted;
  }

  /// Formats both USD and KHR side-by-side, e.g. `$12.50 (51,250 ៛)`.
  static String formatDual(double usdAmount, {int decimals = 2}) {
    return '${formatUsd(usdAmount, decimals: decimals)} (${formatKhrFromUsd(usdAmount)})';
  }

  static String _addCommas(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
