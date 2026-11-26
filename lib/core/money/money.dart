import 'package:intl/intl.dart';

/// Rupee amounts stored as whole paise (minor units).
abstract final class Money {
  static const symbol = '₹';

  /// Formats [minor] paise in the design's style, with Indian digit grouping:
  /// `₹ 86,300`, `₹ 1,12,000.50`, `- ₹ 1,240`.
  ///
  /// Paise are shown only when non-zero, unless [forceDecimals] is set.
  /// [showSign] adds `+ ` to positive amounts.
  static String format(
    int minor, {
    bool showSign = false,
    bool forceDecimals = false,
  }) {
    final absolute = minor.abs();
    final digits = forceDecimals || absolute % 100 != 0 ? 2 : 0;
    final number = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '',
      decimalDigits: digits,
    ).format(absolute / 100).trim();

    final sign = minor < 0
        ? '- '
        : showSign && minor > 0
            ? '+ '
            : '';
    return '$sign$symbol $number';
  }

  static final _parsePattern = RegExp(r'^(\d{1,13})(?:\.(\d{1,2}))?$');

  /// Parses user input such as `1,240`, `1240.5` or `₹ 1,240.50` into paise.
  /// Returns null if the text is not a valid non-negative amount with at most
  /// two decimal places.
  static int? parse(String input) {
    final cleaned = input.replaceAll(RegExp(r'[₹,\s]'), '');
    final match = _parsePattern.firstMatch(cleaned);
    if (match == null) return null;
    final rupees = int.parse(match[1]!);
    final paise = int.parse((match[2] ?? '').padRight(2, '0'));
    return rupees * 100 + paise;
  }
}
