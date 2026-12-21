import 'package:drift/drift.dart';
import 'package:woolet/features/account/data/models/accounts_table.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/category/data/models/categories_table.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

@DataClassName('TransactionRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<TransactionType>()();
  IntColumn get amountMinor => integer()();
  TextColumn get currency => textEnum<AccountCurrency>()();
  IntColumn get accountId => integer().references(Accounts, #id)();
  @ReferenceName('incomingTransfers')
  IntColumn get destinationAccountId =>
      integer().nullable().references(Accounts, #id)();
  IntColumn get destinationAmountMinor => integer().nullable()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  // Local calendar date (yyyy-MM-dd) stays stable across time zone changes.
  TextColumn get date => text()();
  TextColumn get note => text()();
}
