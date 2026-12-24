import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/data/account_repository_impl.dart';
import 'package:woolet/features/account/data/datasource/account_local_data_source.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/category/domain/category.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'starts empty and keeps accounts and their ids across reopening',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final directory = await Directory.systemTemp.createTemp(
        'woolet_accounts_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/woolet.sqlite');
      final database = AppDatabase(NativeDatabase(file));
      final repository = AccountRepositoryImpl(
        AccountLocalDataSource(database.accountDao, preferences),
      );
      late int id;
      try {
        expect(await repository.watchAccounts().first, isEmpty);
        await repository.add((
          name: 'Резерв',
          type: AccountType.savings,
          currency: AccountCurrency.kzt,
          balanceMinor: 150000,
          colorKey: 'green',
          note: 'Подушка',
        ));
        id = (await repository.watchAccounts().first).single.id;
      } finally {
        await database.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final accounts = await AccountRepositoryImpl(
        AccountLocalDataSource(reopened.accountDao, preferences),
      ).watchAccounts().first;
      expect(accounts.single.id, id);
      expect(accounts.single.name, 'Резерв');
      expect(accounts.single.balanceMinor, 150000);
    },
  );

  test('upgrades version 1 and imports user accounts without the old samples', () async {
    const lookalike =
        '{"name":"Основной счёт","type":"card","currency":"kzt","balanceMinor":32000000,"color":"blue","note":""}';
    SharedPreferences.setMockInitialValues({
      'accounts': [
        '{"name":"Резерв","type":"savings","currency":"usd","balanceMinor":499,"color":"green","note":"Резервный"}',
        lookalike,
        lookalike,
        '{"name":"Freedom Card","type":"card","currency":"kzt","balanceMinor":2740000,"color":"blue","note":""}',
        '{"name":"Наличные","type":"cash","currency":"kzt","balanceMinor":5630000,"color":"peach","note":""}',
        '{"name":"Накопительный","type":"savings","currency":"kzt","balanceMinor":10600000,"color":"rose","note":""}',
        '{"name":"USD Wallet","type":"cash","currency":"usd","balanceMinor":25000,"color":"green","note":""}',
      ],
    });
    final preferences = await SharedPreferences.getInstance();
    final directory = await Directory.systemTemp.createTemp(
      'woolet_accounts_v1_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/woolet.sqlite');

    final version1 = AppDatabase(NativeDatabase(file));
    try {
      await version1
          .into(version1.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'existing',
              name: 'Старая категория',
              type: CategoryType.expenses,
              iconKey: 'ellipsis',
              colorKey: 'orange',
              sortOrder: 0,
            ),
          );
      await version1.customStatement('DROP TABLE budget_categories');
      await version1.customStatement('DROP TABLE budgets');
      await version1.customStatement('DROP TABLE transactions');
      await version1.customStatement('DROP TABLE accounts');
      await version1.customStatement('PRAGMA user_version = 1');
    } finally {
      await version1.close();
    }

    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    final repository = AccountRepositoryImpl(
      AccountLocalDataSource(database.accountDao, preferences),
    );
    final accounts = await repository.watchAccounts().first;
    expect(accounts.map((account) => account.name), [
      'Резерв',
      'Основной счёт',
    ]);
    expect(accounts.first.currency, AccountCurrency.usd);
    expect(accounts.first.note, 'Резервный');
    expect(await repository.watchAccounts().first, accounts);
    expect(
      (await database.select(database.categories).getSingle()).id,
      'existing',
    );
  });
}
