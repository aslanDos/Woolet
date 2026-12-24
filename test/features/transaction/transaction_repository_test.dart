import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/transaction/data/datasource/transaction_local_data_source.dart';
import 'package:woolet/features/transaction/data/transaction_repository_impl.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/shared/domain/record_in_use.dart';

void main() {
  late AppDatabase database;
  late TransactionRepositoryImpl repository;
  late File file;

  void open() {
    database = AppDatabase(NativeDatabase(file));
    repository = TransactionRepositoryImpl(
      TransactionLocalDataSource(database.transactionDao),
    );
    addTearDown(database.close);
  }

  setUp(() async {
    final directory = await Directory.systemTemp.createTemp(
      'woolet_transactions_',
    );
    addTearDown(() => directory.delete(recursive: true));
    file = File('${directory.path}/woolet.sqlite');
    open();
    for (final name in ['A', 'B', 'C']) {
      await database.accountDao.add((
        name: name,
        type: AccountType.card,
        currency: AccountCurrency.kzt,
        balanceMinor: 10000,
        colorKey: 'blue',
        note: '',
      ));
    }
    for (final type in CategoryType.values) {
      await database
          .into(database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: type.name,
              name: type.name,
              type: type,
              iconKey: 'gift',
              colorKey: 'blue',
              sortOrder: 0,
            ),
          );
    }
  });

  Future<List<int>> balances() async {
    final rows = await database.accountDao.watchAccounts().first;
    return rows.reversed.map((row) => row.balanceMinor).toList();
  }

  TransactionDetails entry(
    TransactionType type,
    int amount,
    int source, [
    int? destination,
  ]) => TransactionDetails(
    type: type,
    amountMinor: amount,
    accountId: source,
    currency: AccountCurrency.kzt,
    categoryId: type.categoryType?.name,
    destinationAccountId: destination,
    destinationAmountMinor: destination == null ? null : amount,
    date: DateTime(2026, 12, 20),
    note: 'Запись',
  );

  test(
    'deleting a transfer restores both accounts and releases them',
    () async {
      await repository.add(entry(TransactionType.transfer, 500, 1, 2));
      final id = (await repository.watchTransactions().first).single.id;
      for (final account in [1, 2]) {
        await expectLater(
          database.accountDao.deleteAccount(account),
          throwsA(isA<RecordInUse>()),
        );
      }
      expect(await balances(), [9500, 10500, 10000]);
      await repository.delete(id);
      expect(await repository.watchTransactions().first, isEmpty);
      expect(await balances(), [10000, 10000, 10000]);
      await database.accountDao.deleteAccount(2);
      expect(await balances(), [10000, 10000]);
    },
  );

  test(
    'deleting income and expenses restores balances and releases categories',
    () async {
      for (final type in [TransactionType.income, TransactionType.expense]) {
        final details = entry(type, 350, 1);
        await repository.add(details);
        final category = details.categoryId!;
        await expectLater(
          database.categoryDao.deleteCategory(category),
          throwsA(isA<RecordInUse>()),
        );
        await repository.delete(
          (await repository.watchTransactions().first).single.id,
        );
        expect(await balances(), [10000, 10000, 10000]);
        await database.categoryDao.deleteCategory(category);
      }
      expect(await database.select(database.categories).get(), isEmpty);
    },
  );

  test(
    'version 2 upgrade preserves balances and edits survive reopening',
    () async {
      await database.customStatement('DROP TABLE budget_categories');
      await database.customStatement('DROP TABLE budgets');
      await database.customStatement('DROP TABLE transactions');
      await database.customStatement('PRAGMA user_version = 2');
      await database.close();
      open();
      await repository.add(entry(TransactionType.expense, 1250, 1));
      expect(await balances(), [8750, 10000, 10000]);
      final id = (await repository.watchTransactions().first).single.id;
      await repository.update(id, entry(TransactionType.transfer, 2000, 2, 3));
      expect(await balances(), [10000, 8000, 12000]);
      final reversed = entry(TransactionType.transfer, 400, 3, 2);
      await repository.update(id, reversed);
      await repository.update(id, reversed);
      expect(await balances(), [10000, 10400, 9600]);
      await database.close();
      open();
      expect(
        (await repository.watchTransactions().first).single,
        Transaction(id: id, details: reversed),
      );
      expect(await balances(), [10000, 10400, 9600]);
      await repository.update(id, entry(TransactionType.income, 500, 1));
      expect(await balances(), [10500, 10000, 10000]);
      expect(
        (await repository.watchTransactions().first)
            .single
            .details
            .destinationAccountId,
        isNull,
      );
    },
  );

  test('a failed credit rolls back both balances and the edited row', () async {
    await repository.add(entry(TransactionType.expense, 100, 1));
    final original = (await repository.watchTransactions().first).single;
    await database.customStatement('''
      CREATE TRIGGER fail_credit BEFORE UPDATE ON accounts WHEN NEW.id = 3
      BEGIN SELECT RAISE(ABORT, 'credit failed'); END
    ''');
    await expectLater(
      repository.update(
        original.id,
        entry(TransactionType.transfer, 700, 2, 3),
      ),
      throwsA(anything),
    );
    expect(await balances(), [9900, 10000, 10000]);
    expect((await repository.watchTransactions().first).single, original);
  });

  test(
    'concurrent operations accumulate and same-account transfers are rejected',
    () async {
      await Future.wait([
        repository.add(entry(TransactionType.income, 51, 1)),
        repository.add(entry(TransactionType.expense, 100, 1)),
        repository.add(entry(TransactionType.transfer, 400, 1, 2)),
      ]);
      await expectLater(
        repository.add(entry(TransactionType.transfer, 100, 2, 2)),
        throwsArgumentError,
      );
      expect(await balances(), [9551, 10400, 10000]);
      expect(await repository.watchTransactions().first, hasLength(3));
    },
  );
}
