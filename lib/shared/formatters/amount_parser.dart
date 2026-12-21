final _amountPattern = RegExp(r'^-?\d{1,12}(?:[,.]\d{1,2})?$');

/// Formats minor units for editing without grouping or currency symbols.
String formatAmountInput(int amountMinor) {
  final absolute = amountMinor.abs();
  final sign = amountMinor < 0 ? '-' : '';
  final whole = absolute ~/ 100;
  final fraction = absolute % 100;
  if (fraction == 0) return '$sign$whole';
  return '$sign$whole,${fraction.toString().padLeft(2, '0')}';
}

/// Parses decimal input into minor units without floating point arithmetic.
int? parseAmountMinor(String input) {
  final normalized = input.replaceAll(RegExp(r'\s'), '');
  if (!_amountPattern.hasMatch(normalized)) return null;

  final negative = normalized.startsWith('-');
  final parts = (negative ? normalized.substring(1) : normalized).split(
    RegExp(r'[,.]'),
  );
  final whole = int.parse(parts.first);
  final fraction = parts.length == 2
      ? int.parse(parts.last.padRight(2, '0'))
      : 0;
  final amount = whole * 100 + fraction;
  return negative ? -amount : amount;
}
