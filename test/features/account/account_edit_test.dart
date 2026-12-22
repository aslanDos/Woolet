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
import 'package:woolet/features/account/pages/accounts_page.dart';
import 'package:woolet/features/account/widgets/accounts_sheet.dart';
import 'package:woolet/shared/widgets/amount_field.dart';

void main() {
  testWidgets(
    'tap edits an account and long press edits it inside the picker',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = AccountRepositoryImpl(
        AccountLocalDataSource(database.accountDao, preferences),
      );
      late AccountsCubit cubit;
      await tester.runAsync(() async {
        await repository.add((
          name: 'Кошелёк',
          type: AccountType.cash,
          currency: AccountCurrency.usd,
          balanceMinor: -5,
          colorKey: 'rose',
          note: 'В поездку',
        ));
        cubit = AccountsCubit(repository);
        await cubit.stream.firstWhere(
          (state) => state.status == AccountsStatus.ready,
        );
      });
      addTearDown(cubit.close);
      final original = cubit.state.accounts.single;
      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: AccountsPage()),
          ),
        ),
      );
      await tester.tap(find.text('Кошелёк'));
      await tester.pumpAndSettle();
      expect(find.text('Редактировать счёт'), findsOneWidget);
      final swatch = find.descendant(
        of: find.bySemanticsLabel(AppPaletteColor.rose.label),
        matching: find.byType(Material),
      );
      final palette = AppPaletteColor.rose.palette(tester.element(swatch));
      expect(tester.widget<Material>(swatch).color, palette.ink);
      expect(find.text('USD'), findsOneWidget);
      expect(find.text('В поездку'), findsOneWidget);
      expect(
        tester.widget<AmountField>(find.byType(AmountField)).controller.text,
        '-0,05',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Название счёта'),
        'Запас',
      );
      await tester.runAsync(() async {
        final updated = cubit.stream.firstWhere(
          (state) => state.accounts.single.name == 'Запас',
        );
        await tester.tap(find.text('Сохранить'));
        await updated;
      });
      await tester.pumpAndSettle();
      final updated = cubit.state.accounts.single;
      expect(updated.id, original.id);
      expect(updated.currency, original.currency);
      expect(updated.balanceMinor, original.balanceMinor);
      expect(updated.type, original.type);
      expect(updated.colorKey, original.colorKey);
      expect(updated.note, original.note);

      final selection = showAccountsSheet(
        tester.element(find.byType(AccountsPage)),
      );
      await tester.pumpAndSettle();
      final card = find.descendant(
        of: find.byType(AccountsSheet),
        matching: find.text('Запас'),
      );
      await tester.longPress(card);
      await tester.pumpAndSettle();
      expect(find.text('Редактировать счёт'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Название счёта'),
        'Черновик',
      );
      await tester.tap(find.byTooltip('Закрыть').last);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(await selection, updated);
    },
  );
}
