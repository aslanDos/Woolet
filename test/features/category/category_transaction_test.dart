import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/data/account_repository_impl.dart';
import 'package:woolet/features/account/data/datasource/account_local_data_source.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/data/budget_repository_impl.dart';
import 'package:woolet/features/budget/data/datasource/budget_local_data_source.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/data/category_repository_impl.dart';
import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/home/pages/home_page.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/data/datasource/transaction_local_data_source.dart';
import 'package:woolet/features/transaction/data/transaction_repository_impl.dart';
import 'package:woolet/shared/widgets/amount_field.dart';

void main() {
  testWidgets(
    'saving an income links to its category and reflects later edits',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = CategoryRepositoryImpl(
        CategoryLocalDataSource(database.categoryDao, preferences),
      );
      final accountRepository = AccountRepositoryImpl(
        AccountLocalDataSource(database.accountDao, preferences),
      );
      late BudgetsCubit budgets;
      late TransactionsCubit transactions;
      late CategoriesCubit categories;
      late AccountsCubit accounts;
      await tester.runAsync(() async {
        budgets = BudgetsCubit(
          BudgetRepositoryImpl(BudgetLocalDataSource(database.budgetDao)),
        );
        await budgets.stream.firstWhere(
          (state) => state.status == BudgetsStatus.ready,
        );
        transactions = TransactionsCubit(
          TransactionRepositoryImpl(
            TransactionLocalDataSource(database.transactionDao),
          ),
        );
        await transactions.stream.firstWhere(
          (state) => state.status == TransactionsStatus.ready,
        );
        await accountRepository.add((
          name: 'Рабочая карта',
          type: AccountType.card,
          currency: AccountCurrency.kzt,
          balanceMinor: 20000,
          colorKey: 'blue',
          note: '',
        ));
        accounts = AccountsCubit(accountRepository);
        await accounts.stream.firstWhere(
          (state) => state.status == AccountsStatus.ready,
        );
        categories = CategoriesCubit(repository);
        await categories.stream.firstWhere(
          (state) => state.status == CategoriesStatus.ready,
        );
      });
      addTearDown(budgets.close);
      addTearDown(categories.close);
      addTearDown(accounts.close);
      addTearDown(transactions.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: budgets),
            BlocProvider.value(value: accounts),
            BlocProvider.value(value: categories),
            BlocProvider.value(value: transactions),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: HomePage()),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Добавить операцию'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Доход'));
      await tester.pumpAndSettle();
      expect(find.text('Зарплата'), findsOneWidget);
      expect(find.text('Еда'), findsNothing);
      await tester.enterText(
        find.descendant(
          of: find.byType(AmountField),
          matching: find.byType(EditableText),
        ),
        '100',
      );
      await tester.runAsync(() async {
        final saved = transactions.stream.firstWhere(
          (state) => state.transactions.isNotEmpty,
        );
        final changed = accounts.stream.first;
        await tester.tap(find.text('Сохранить'));
        await Future.wait([saved, changed]);
      });
      await tester.pumpAndSettle();
      expect(find.text('Зарплата'), findsOneWidget);
      expect(find.text('Сегодня · Рабочая карта'), findsOneWidget);

      final originalId = transactions.state.transactions.single.id;
      expect(accounts.state.accounts.single.balanceMinor, 30000);

      // On short screens the list scrolls behind the fixed add button.
      await tester.binding.setSurfaceSize(const Size(360, 480));
      await tester.pumpAndSettle();
      final list = find.byType(ListView);
      final addButton = find.byTooltip('Добавить операцию');
      final buttonTop = tester.getTopLeft(addButton).dy;
      expect(
        tester.getBottomLeft(list).dy,
        tester.getBottomLeft(find.byType(HomePage)).dy,
      );
      await tester.drag(list, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(addButton).dy, buttonTop);
      expect(
        tester.getBottomLeft(find.byKey(ValueKey(originalId))).dy,
        lessThan(buttonTop),
      );
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сегодня · Рабочая карта'));
      await tester.pumpAndSettle();
      expect(find.text('Редактировать транзакцию'), findsOneWidget);
      expect(
        tester.widget<AmountField>(find.byType(AmountField)).controller.text,
        '100',
      );
      await tester.enterText(
        find.descendant(
          of: find.byType(AmountField),
          matching: find.byType(EditableText),
        ),
        '25,50',
      );
      await tester.runAsync(() async {
        final saved = transactions.stream.first;
        final changed = accounts.stream.first;
        await tester.tap(find.text('Сохранить'));
        await Future.wait([saved, changed]);
      });
      await tester.pumpAndSettle();
      expect(transactions.state.transactions.single.id, originalId);
      expect(accounts.state.accounts.single.balanceMinor, 22550);
      expect(find.text('Редактировать транзакцию'), findsNothing);

      final salary = categories.state.categories.singleWhere(
        (category) => category.name == 'Зарплата',
      );
      await tester.runAsync(() async {
        final updated = categories.stream.firstWhere(
          (state) => state.categories.any((item) => item.name == 'Оклад'),
        );
        await categories.update(salary.id, (
          name: 'Оклад',
          iconKey: 'gift',
          colorKey: salary.colorKey,
        ));
        await updated;
      });
      await tester.pumpAndSettle();
      expect(find.text('Оклад'), findsOneWidget);
      expect(find.text('Зарплата'), findsNothing);

      await tester.tap(find.text('Оклад'));
      await tester.pumpAndSettle();
      final trash = find.byTooltip('Удалить транзакцию');
      await tester.tap(trash);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(transactions.state.transactions.single.id, originalId);
      await tester.tap(trash);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final removed = transactions.stream.first;
        final changed = accounts.stream.first;
        await tester.tap(find.text('Удалить'));
        await Future.wait([removed, changed])
            .timeout(const Duration(seconds: 5));
      });
      await tester.pumpAndSettle();
      expect(find.text('Редактировать транзакцию'), findsNothing);
      expect(find.text('У вас пока нет операций.'), findsOneWidget);
      expect(accounts.state.accounts.single.balanceMinor, 20000);
    },
  );
}
