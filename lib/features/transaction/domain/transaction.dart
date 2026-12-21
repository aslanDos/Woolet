import 'package:equatable/equatable.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/category/domain/category.dart';

enum TransactionType {
  expense(CategoryType.expenses),
  income(CategoryType.income),
  transfer(null);

  const TransactionType(this.categoryType);
  final CategoryType? categoryType;
}

class TransactionDetails extends Equatable {
  const TransactionDetails({
    required this.type,
    required this.amountMinor,
    required this.categoryId,
    required this.date,
    required this.note,
    required this.accountId,
    required this.currency,
    this.destinationAccountId,
    this.destinationAmountMinor,
  });

  final TransactionType type;
  final int amountMinor;
  final String? categoryId;
  final DateTime date;
  final String note;
  final int accountId;
  final int? destinationAccountId;
  final int? destinationAmountMinor;
  final AccountCurrency currency;

  @override
  List<Object?> get props => [
    type,
    amountMinor,
    categoryId,
    date,
    note,
    accountId,
    currency,
    destinationAccountId,
    destinationAmountMinor,
  ];
}

class Transaction extends Equatable {
  const Transaction({required this.id, required this.details});

  final int id;
  final TransactionDetails details;

  @override
  List<Object> get props => [id, details];
}
