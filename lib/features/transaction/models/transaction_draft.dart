import 'package:intl/intl.dart';

enum TransactionType { expense, income, transfer }

/// Form input with the amount stored in minor currency units.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amountMinor,
    required this.category,
    required this.iconAsset,
    required this.date,
    required this.note,
    this.transferAccounts,
  });

  final TransactionType type;
  final int amountMinor;
  final String category;
  final String iconAsset;
  final DateTime date;
  final String note;
  final ({String from, String to})? transferAccounts;

  String get displayAmount {
    final format = NumberFormat.decimalPatternDigits(
      locale: 'ru',
      decimalDigits: amountMinor % 100 == 0 ? 0 : 2,
    );
    final prefix = switch (type) {
      TransactionType.expense => '− ',
      TransactionType.income => '+ ',
      TransactionType.transfer => '',
    };
    return '$prefix${format.format(amountMinor / 100)} ₸';
  }
}
