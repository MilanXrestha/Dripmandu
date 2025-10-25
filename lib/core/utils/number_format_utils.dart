/// Utility class for formatting numbers and currency, with support for Devanagari numerals.
class NumberFormatUtils {
  static const Map<String, String> _devanagariDigits = {
    '0': '०',
    '1': '१',
    '2': '२',
    '3': '३',
    '4': '४',
    '5': '५',
    '6': '६',
    '7': '७',
    '8': '८',
    '9': '९',
    '.': '.',
    ',': ',',
  };

  /// Formats an integer number based on the specified locale.
  /// Returns Devanagari numerals for Nepali locale ('ne').
  static String formatNumber(int number, String locale) {
    final numberStr = number.toString();
    return locale.toLowerCase().contains('ne')
        ? convertToDevanagari(numberStr)
        : numberStr;
  }

  /// Formats a double number with specified decimal places based on the locale.
  /// Returns Devanagari numerals for Nepali locale ('ne').
  static String formatDouble(double number, String locale, {int decimals = 0}) {
    final numberStr = number.toStringAsFixed(decimals);
    return locale.toLowerCase().contains('ne')
        ? convertToDevanagari(numberStr)
        : numberStr;
  }

  /// Formats a currency amount with the appropriate symbol and numerals.
  /// Uses 'रू' for Nepali locale ('ne') and 'Rs' otherwise.
  static String formatCurrency(double amount, String locale) {
    final formattedAmount = amount.toStringAsFixed(0);
    return locale.toLowerCase().contains('ne')
        ? 'रू ${convertToDevanagari(formattedAmount)}'
        : 'Rs $formattedAmount';
  }

  /// Converts a string of digits to Devanagari numerals.
  static String convertToDevanagari(String input) {
    return input
        .split('')
        .map((char) => _devanagariDigits[char] ?? char)
        .join();
  }
}
