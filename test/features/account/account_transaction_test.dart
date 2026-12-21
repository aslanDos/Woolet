import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/data/account_repository_impl.dart';
import 'package:woolet/features/account/data/datasource/account_local_data_source.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/widgets/accounts_sheet.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/data/datasource/transaction_local_data_source.dart';
import 'package:woolet/features/transaction/data/transaction_repository_impl.dart';
import 'package:woolet/features/category/data/category_repository_impl.dart';
import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/widgets/transaction_form_sheet.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/account_selector.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/save_button.dart';

void main() {
  testWidgets(
    'opens the account picker and saves the selected transfer direction',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = AccountRepositoryImpl(
        AccountLocalDataSource(database.accountDao, preferences),
      );
      late AccountsCubit accounts;
      late TransactionsCubit transactions;
      late CategoriesCubit categories;
      await tester.runAsync(() async {
        transactions = TransactionsCubit(
          TransactionRepositoryImpl(
            TransactionLocalDataSource(database.transactionDao),
          ),
        );
        await transactions.stream.firstWhere(
          (state) => state.status == TransactionsStatus.ready,
        );
        accounts = AccountsCubit(repository);
        categories = CategoriesCubit(
          CategoryRepositoryImpl(
            CategoryLocalDataSource(database.categoryDao, preferences),
          ),
        );
        await Future.wait([
          accounts.stream.firstWhere(
            (state) => state.status == AccountsStatus.ready,
          ),
          categories.stream.firstWhere(
            (state) => state.status == CategoriesStatus.ready,
          ),
        ]);
      });
      addTearDown(accounts.close);
      addTearDown(transactions.close);
      addTearDown(categories.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: accounts),
            BlocProvider.value(value: categories),
            BlocProvider.value(value: transactions),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showTransactionFormSheet(context),
                  child: const Text('Открыть операцию'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Открыть операцию'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SaveButton>(find.byType(SaveButton)).onPressed,
        isNull,
      );
      await tester.tap(find.text('Выбрать счёт'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountsSheet), findsOneWidget);
      expect(
        find.text('У вас пока нет счетов. Добавьте счёт для операции.'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Добавить счёт'));
      await tester.pumpAndSettle();
      expect(find.text('Новый счёт'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Название счёта'),
        'Карта',
      );
      await tester.runAsync(() async {
        final created = accounts.stream.firstWhere(
          (state) => state.accounts.any((account) => account.name == 'Карта'),
        );
        await tester.tap(find.text('Создать счёт'));
        await created;
      });
      await tester.pumpAndSettle();
      expect(find.text('Новый счёт'), findsNothing);
      expect(find.byType(AccountsSheet), findsOneWidget);

      await tester.runAsync(() async {
        final loaded = accounts.stream.firstWhere(
          (state) => state.accounts.length == 3,
        );
        for (final (name, currency, type, color) in [
          ('Доллары', AccountCurrency.usd, AccountType.card, 'rose'),
          ('Копилка', AccountCurrency.kzt, AccountType.savings, 'green'),
        ]) {
          await repository.add((
            name: name,
            type: type,
            currency: currency,
            balanceMinor: 25000,
            colorKey: color,
            note: '',
          ));
        }
        await loaded;
      });
      await tester.pumpAndSettle();
      final sheet = find.byType(AccountsSheet);
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('Доллары')),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<AmountField>(find.byType(AmountField)).currencySymbol,
        r'$',
      );

      void checkIcon(String name, String asset, AppPaletteColor color) {
        final row = find.widgetWithText(AccountSelector, name).hitTestable();
        final palette = color.palette(tester.element(row));
        final icon = tester.widget<AppRowIcon>(
          find.descendant(of: row, matching: find.byType(AppRowIcon)),
        );
        expect(icon.asset, asset);
        expect(icon.foregroundColor, palette.ink);
        expect(icon.backgroundColor, palette.surface);
      }

      checkIcon('Доллары', AppIcons.creditCard, AppPaletteColor.rose);
      await tester.tap(find.text('Перевод'));
      await tester.pumpAndSettle();
      checkIcon('Доллары', AppIcons.creditCard, AppPaletteColor.rose);
      checkIcon('Копилка', AppIcons.piggyBank, AppPaletteColor.green);
      final transferDestination = find.text('Копилка');
      await tester.tap(transferDestination);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: sheet, matching: find.text('Доллары')),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: sheet, matching: find.text('Карта')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Поменять счета местами'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<AmountField>(find.byType(AmountField)).currencySymbol,
        '₸',
      );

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
      final saved = transactions.state.transactions.single.details;
      expect(saved.destinationAmountMinor, 20);
      final byName = {
        for (final account in accounts.state.accounts) account.name: account.id,
      };
      expect(saved.type, TransactionType.transfer);
      expect(saved.accountId, byName['Карта']);
      expect(saved.destinationAccountId, byName['Доллары']);
    },
  );
}
