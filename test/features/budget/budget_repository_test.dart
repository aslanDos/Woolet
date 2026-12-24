import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/budget/data/budget_repository_impl.dart';
import 'package:woolet/features/budget/data/datasource/budget_local_data_source.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/shared/domain/record_in_use.dart';

void main() {
  BudgetDetails details({
    List<String> ids = const ['b', 'a'],
    int limit = 10001,
    int end = 31,
  }) => BudgetDetails(
    name: 'План',
    limitMinor: limit,
    start: DateTime(2026, 1, 1),
    end: DateTime(2026, 1, end),
    categoryIds: ids,
  );
  Transaction entry(
    int day, {
    String category = 'a',
    AccountCurrency currency = AccountCurrency.kzt,
    TransactionType type = TransactionType.expense,
  }) => Transaction(
    id: day,
    details: TransactionDetails(
      type: type,
      amountMinor: 101,
      categoryId: category,
      date: DateTime(2026, 1, day, 22),
      note: '',
      accountId: 1,
      currency: currency,
    ),
  );

  test(
    'inclusive local dates, only matching expenses, converted minor units',
    () {
      final budget = Budget(id: 1, details: details());
      final usage = budget.usage([
        entry(0),
        entry(1),
        entry(2, category: 'c'),
        entry(3, type: TransactionType.income),
        entry(4, type: TransactionType.transfer),
        entry(31, category: 'b', currency: AccountCurrency.usd),
        entry(32),
      ]);
      expect(usage.spentMinor, 50601);
      expect(usage.expenses.map((item) => item.id), [1, 31]);
      expect(budget.active(DateTime(2025, 12, 31)), false);
      expect(budget.active(DateTime(2026, 1, 31, 23)), true);
      expect(budget.daysLeft(DateTime(2026, 1, 31, 23)), 1);
      expect(budget.finished(DateTime(2026, 2)), true);
      expect(budget.daysLeft(DateTime(2026, 2)), 0);
    },
  );

  test(
    'upgrade v3, reopen links, reject invalid changes and preserve balances',
    () async {
      final directory = await Directory.systemTemp.createTemp('woolet_budget');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/db');
      AppDatabase open() {
        final db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        return db;
      }

      final old = open();
      for (final id in ['a', 'b', 'income']) {
        await old.categoryDao.add(
          id,
          id == 'income' ? CategoryType.income : CategoryType.expenses,
          (name: id, iconKey: 'gift', colorKey: 'blue'),
        );
      }
      await old.accountDao.add((
        name: 'A',
        type: AccountType.cash,
        currency: AccountCurrency.kzt,
        balanceMinor: 10000,
        colorKey: 'blue',
        note: '',
      ));
      await old.transactionDao.save(entry(1).details);
      await old.customStatement('DROP TABLE budget_categories');
      await old.customStatement('DROP TABLE budgets');
      await old.customStatement('PRAGMA user_version = 3');
      await old.close();

      var db = open();
      BudgetRepositoryImpl repo() =>
          BudgetRepositoryImpl(BudgetLocalDataSource(db.budgetDao));
      await repo().save(details());
      final saved = (await repo().watchBudgets().first).single;
      await db.close();
      db = open();
      expect((await repo().watchBudgets().first).single, saved);
      expect(saved.details, details());
      await expectLater(
        db.categoryDao.deleteCategory('b'),
        throwsA(isA<RecordInUse>().having((e) => e.byBudget, 'budget', true)),
      );
      for (final invalid in [
        details(limit: 0),
        details(limit: 100000000000000),
        details(ids: []),
        details(ids: ['income']),
        details(ids: ['a', 'a']),
        details(ids: ['unknown']),
        details(end: 0),
      ]) {
        await expectLater(
          repo().save(invalid, id: saved.id),
          throwsArgumentError,
        );
      }
      expect((await repo().watchBudgets().first).single, saved);
      final changed = details(ids: ['a'], limit: 99999999999999);
      await repo().save(changed, id: saved.id);
      expect((await repo().watchBudgets().first).single.details, changed);
      await db.categoryDao.deleteCategory('b');
      await repo().delete(saved.id);
      expect(await repo().watchBudgets().first, isEmpty);
      expect(await db.select(db.budgetCategories).get(), isEmpty);
      final row = (await db.transactionDao.watchTransactions().first).single;
      expect(row.categoryId, 'a');
      expect(row.accountId, 1);
      expect(row.date, '2026-01-01');
      expect(
        (await db.accountDao.watchAccounts().first).single.balanceMinor,
        9899,
      );
    },
  );
}
