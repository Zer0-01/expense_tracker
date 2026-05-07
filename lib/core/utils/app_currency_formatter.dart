import 'package:intl/intl.dart';
import 'package:intl/number_symbols_data.dart';

class AppCurrencyFormatter {
  const AppCurrencyFormatter._();

  static String formatAmount(num amount, {String? locale}) {
    return NumberFormat.simpleCurrency(
      locale: locale,
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatDecimalString(String amount, {String? locale}) {
    final normalized = amount.trim();
    if (normalized.isEmpty) {
      return formatAmount(0, locale: locale);
    }

    final isNegative = normalized.startsWith('-');
    final unsignedValue = isNegative ? normalized.substring(1) : normalized;
    final parts = unsignedValue.split('.');
    final integerPartRaw = parts.first;
    final fractionPartRaw = parts.length > 1 ? parts[1] : '00';
    final integerDigits =
        integerPartRaw.isEmpty
            ? '0'
            : integerPartRaw.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final localeKey = (locale ?? Intl.getCurrentLocale()).replaceAll('-', '_');
    final symbols =
        numberFormatSymbols[localeKey] ?? numberFormatSymbols['en_US']!;
    final groupedInteger = _groupDigits(
      integerDigits.isEmpty ? '0' : integerDigits,
      symbols.GROUP_SEP,
    );
    final decimalSeparator = symbols.DECIMAL_SEP;
    final currencyFormat = NumberFormat.simpleCurrency(
      locale: locale,
      decimalDigits: 2,
    );
    final formattedZero = currencyFormat.format(0);
    final zeroNumber = NumberFormat.decimalPattern(locale).format(0);
    final currencyPrefix = formattedZero.split(zeroNumber).first;
    final currencySuffix = formattedZero.split(zeroNumber).last;
    final normalizedFraction = '${fractionPartRaw}00'.substring(0, 2);
    final sign = isNegative ? '-' : '';

    return '$sign$currencyPrefix$groupedInteger$decimalSeparator$normalizedFraction$currencySuffix';
  }

  static String _groupDigits(String digits, String groupSeparator) {
    final buffer = StringBuffer();

    for (var index = 0; index < digits.length; index++) {
      final remaining = digits.length - index;
      buffer.write(digits[index]);

      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(groupSeparator);
      }
    }

    return buffer.toString();
  }
}
