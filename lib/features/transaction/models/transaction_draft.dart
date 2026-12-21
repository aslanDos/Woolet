import 'package:intl/intl.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';

enum TransactionType { expense, income, transfer }

/// Form input with the amount stored in minor currency units.
class TransactionDraft {
  const TransactionDraft({
    required this.type,
    required this.amountMinor,
    required this.categoryId,
    required this.date,
    required this.note,
    required this.accountId,
    required this.currency,
    this.destinationAccountId,
  });

  final TransactionType type;
  final int amountMinor;
  final String? categoryId;
  final DateTime date;
  final String note;
  final int accountId;
  final int? destinationAccountId;
  final AccountCurrency currency;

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
    return '$prefix${format.format(amountMinor / 100)} ${currency.symbol}';
  }
}
