final _amountPattern = RegExp(r'^-?\d{1,12}(?:[,.]\d{1,2})?$');

final _thousands = RegExp(r'\d(?=(?:\d{3})+(?!\d))');

/// Groups unspaced digits without changing the sign or partial decimal input.
String groupAmountDigits(String input) =>
    input.replaceAllMapped(_thousands, (match) => '${match[0]} ');

/// Formats minor units for editing without a currency symbol.
String formatAmountInput(int amountMinor) {
  final absolute = amountMinor.abs();
  final sign = amountMinor < 0 ? '-' : '';
  final whole = groupAmountDigits((absolute ~/ 100).toString());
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
