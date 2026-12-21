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
import 'package:woolet/features/category/data/category_repository_impl.dart';
import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/home/pages/home_page.dart';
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
      late CategoriesCubit categories;
      late AccountsCubit accounts;
      await tester.runAsync(() async {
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
      addTearDown(categories.close);
      addTearDown(accounts.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accounts),
            BlocProvider.value(value: categories),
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
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(find.text('Зарплата'), findsOneWidget);
      expect(find.text('Сегодня · Рабочая карта'), findsOneWidget);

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
    },
  );
}
