import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

extension TransactionStyle on TransactionDetails {
  String get displayAmount {
    final prefix = switch (type) {
      TransactionType.expense => '− ',
      TransactionType.income => '+ ',
      TransactionType.transfer => '',
    };
    return '$prefix${currency.formatBalance(amountMinor)}';
  }
}
