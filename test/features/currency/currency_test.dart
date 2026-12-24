import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/account/widgets/account_form_sheet.dart';
import 'package:woolet/features/currency/cubit/currencies_cubit.dart';
import 'package:woolet/features/currency/data/currency_repository_impl.dart';
import 'package:woolet/features/currency/data/datasource/currency_local_data_source.dart';
import 'package:woolet/features/currency/domain/currency.dart';
import 'package:woolet/features/currency/domain/currency_repository.dart';
import 'package:woolet/features/currency/widgets/currency_card.dart';
import 'package:woolet/features/services/pages/services_page.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repository = CurrencyRepositoryImpl(
    CurrencyLocalDataSource(rootBundle),
  );

  test(
    'catalog has unique codes and matches supported account symbols',
    () async {
      final entries = await repository.load();
      expect(entries.length, 15);
      expect(entries.map((e) => e.code).toSet(), hasLength(entries.length));
      for (final entry in entries) {
        expect(entry.code, matches(RegExp(r'^[A-Z]{3}$')));
        expect(entry.name.trim(), isNotEmpty);
        expect(entry.symbol.trim(), isNotEmpty);
      }
      for (final value in AccountCurrency.values) {
        expect(
          entries.singleWhere((e) => e.code == value.code).symbol,
          value.symbol,
        );
      }
    },
  );

  test('failed loading can be retried', () async {
    final cubit = CurrenciesCubit(_FailOnce(repository));
    addTearDown(cubit.close);
    expect((await cubit.stream.first).status, CurrenciesStatus.failed);
    await cubit.load();
    expect(cubit.state.currencies, hasLength(15));
  });

  Future<void> pump(
    WidgetTester tester,
    Widget body,
    ThemeData theme,
    Size size,
  ) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late CurrenciesCubit cubit;
    await tester.runAsync(() async {
      cubit = CurrenciesCubit(repository);
      await cubit.stream.first;
    });
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: theme,
          home: Scaffold(body: body),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('services shows the catalog at 320dp in ${theme.brightness}', (
      tester,
    ) async {
      await pump(tester, const ServicesPage(), theme, const Size(320, 640));
      await tester.tap(find.text('Валюты'));
      await tester.pumpAndSettle();
      expect(find.byType(CurrencyCard), findsNWidgets(15));
      expect(find.text('Казахстанский тенге'), findsOneWidget);
      expect(find.text('KZT'), findsOneWidget);
      final card = find.ancestor(
        of: find.text('₸'),
        matching: find.byType(AppCategoryCard),
      );
      expect(tester.widget<AppCategoryCard>(card).symbol, '₸');
      expect(tester.widget<AppCategoryCard>(card).iconAsset, isNull);
      await tester.ensureVisible(find.text('THB'));
      await tester.pumpAndSettle();
      expect(find.text('THB').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('new account uses the selected currency and preserves input', (
    tester,
  ) async {
    AccountDetails? saved;
    await pump(
      tester,
      AccountFormSheet(
        onSave: (details) async {
          saved = details;
        },
      ),
      AppTheme.light(),
      const Size(393, 852),
    );
    await tester.enterText(find.byType(EditableText).first, 'Карта');
    await tester.tap(find.text('KZT'));
    await tester.pumpAndSettle();
    expect(
      find.byType(CurrencyCard),
      findsNWidgets(AccountCurrency.values.length),
    );
    await tester.tap(find.text('Доллар США'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<AmountField>(find.byType(AmountField)).currencySymbol,
      r'$',
    );
    await tester.tap(find.text('Создать счёт'));
    await tester.pumpAndSettle();
    expect(saved?.currency, AccountCurrency.usd);
    expect(saved?.name, 'Карта');
  });
}

class _FailOnce implements CurrencyRepository {
  _FailOnce(this.repository);
  final CurrencyRepository repository;
  bool failed = false;

  @override
  Future<List<Currency>> load() async {
    if (!failed) {
      failed = true;
      throw const FormatException();
    }
    return repository.load();
  }
}
