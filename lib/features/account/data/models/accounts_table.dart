import 'package:drift/drift.dart';
import 'package:woolet/features/account/domain/account.dart';

@DataClassName('AccountRow')
class Accounts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<AccountType>()();
  TextColumn get currency => textEnum<AccountCurrency>()();
  IntColumn get balanceMinor => integer()();
  TextColumn get colorKey => text()();
  TextColumn get note => text()();
}
