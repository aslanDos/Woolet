import 'package:drift/drift.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/data/models/accounts_table.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/shared/domain/record_in_use.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [Accounts, CompletedDataMigrations])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.attachedDatabase);

  Future<void> importAccounts(
    String migrationId,
    Iterable<AccountDetails> Function() readLegacyAccounts,
  ) => transaction(() async {
    final completed = await (select(
      completedDataMigrations,
    )..where((row) => row.id.equals(migrationId))).getSingleOrNull();
    if (completed != null) return;

    await batch((batch) {
      batch.insertAll(accounts, readLegacyAccounts().map(_toCompanion));
    });
    await into(completedDataMigrations)
        .insert(CompletedDataMigrationsCompanion.insert(id: migrationId));
  });

  Stream<List<AccountRow>> watchAccounts() {
    final query = select(accounts)
      ..orderBy([(row) => OrderingTerm.desc(row.id)]);
    return query.watch();
  }

  Future<void> add(AccountDetails details) async {
    await into(accounts).insert(_toCompanion(details));
  }

  Future<void> updateAccount(int id, AccountDetails details) async {
    final query = update(accounts)..where((row) => row.id.equals(id));
    final count = await query.write(_toCompanion(details));
    if (count != 1) throw StateError('Account not found: $id');
  }

  AccountsCompanion _toCompanion(AccountDetails details) =>
      AccountsCompanion.insert(
        name: details.name,
        type: details.type,
        currency: details.currency,
        balanceMinor: details.balanceMinor,
        colorKey: details.colorKey,
        note: details.note,
      );

  Future<void> deleteAccount(int id) async {
    final linked = select(attachedDatabase.transactions)
      ..where(
        (row) => row.accountId.equals(id) | row.destinationAccountId.equals(id),
      );
    final query = delete(accounts)
      ..where((row) => row.id.equals(id) & notExistsQuery(linked));
    if (await query.go() == 0) throw const RecordInUse();
  }
}
