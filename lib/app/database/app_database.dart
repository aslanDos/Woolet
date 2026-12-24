import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:woolet/features/account/data/models/account_dao.dart';
import 'package:woolet/features/account/data/models/accounts_table.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/budget/data/models/budget_dao.dart';
import 'package:woolet/features/budget/data/models/budgets_table.dart';
import 'package:woolet/features/category/data/models/categories_table.dart';
import 'package:woolet/features/category/data/models/category_dao.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/transaction/data/models/transaction_dao.dart';
import 'package:woolet/features/transaction/data/models/transactions_table.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

part 'app_database.g.dart';

class CompletedDataMigrations extends Table {
  TextColumn get id => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Categories,
    CompletedDataMigrations,
    Accounts,
    Transactions,
    Budgets,
    BudgetCategories,
  ],
  daos: [CategoryDao, AccountDao, TransactionDao, BudgetDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'woolet',
              native: const DriftNativeOptions(
                databaseDirectory: getApplicationSupportDirectory,
              ),
            ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(accounts);
      if (from < 3) await migrator.createTable(transactions);
      if (from < 4) {
        await migrator.createTable(budgets);
        await migrator.createTable(budgetCategories);
      }
    },
  );
}
