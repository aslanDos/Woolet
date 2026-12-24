import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/budget/domain/budget_repository.dart';
import 'package:woolet/features/budget/pages/budget_detail_page.dart';
import 'package:woolet/features/budget/pages/budgets_page.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';
import 'package:woolet/features/services/pages/services_page.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/domain/transaction_repository.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_trailing_chevron.dart';
import 'package:woolet/shared/widgets/date_selector.dart';

class _Budgets implements BudgetRepository {
  final updates = StreamController<List<Budget>>();
  bool fail = true;
  @override
  Stream<List<Budget>> watchBudgets() => updates.stream;
  @override
  Future<void> save(BudgetDetails details, {int? id}) async {
    if (fail) {
      fail = false;
      throw StateError('write failed');
    }
    updates.add([Budget(id: id ?? 1, details: details)]);
  }

  @override
  Future<void> delete(int id) async => updates.add([]);
}

class _Categories extends Fake implements CategoryRepository {
  @override
  Stream<List<Category>> watchCategories() => Stream.value([
    for (final name in [
      'Еда',
      'Спорт',
      'Очень длинное название категории расходов для проверки',
    ])
      Category(
        id: name,
        name: name,
        type: CategoryType.expenses,
        iconKey: 'gift',
        colorKey: 'blue',
      ),
  ]);
}

class _Transactions extends Fake implements TransactionRepository {
  @override
  Stream<List<Transaction>> watchTransactions() => Stream.value([]);
}

void main() {
  testWidgets('compact date keeps its leading inset when space is available', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: DateSelector(
                date: DateTime(2026, 12),
                compact: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final left = tester.getTopLeft(find.byType(DateSelector)).dx;
    expect(
      tester.getTopLeft(find.byType(AppRowIcon)).dx,
      left + AppSpacings.space8,
    );
  });

  for (final dark in [false, true]) {
    testWidgets('budget flow at 320 dp, dark=$dark', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = _Budgets()..updates.add([]);
      addTearDown(repo.updates.close);
      final router = GoRouter(
        initialLocation: AppRoutes.services,
        routes: [
          GoRoute(
            path: AppRoutes.services,
            builder: (_, _) => const Scaffold(body: ServicesPage()),
          ),
          GoRoute(
            path: AppRoutes.budgets,
            builder: (_, _) => const BudgetsPage(),
          ),
          GoRoute(
            path: AppRoutes.budgetDetail,
            builder: (_, state) =>
                BudgetDetailPage(id: int.parse(state.pathParameters['id']!)),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => BudgetsCubit(repo)),
            BlocProvider(create: (_) => CategoriesCubit(_Categories())),
            BlocProvider(create: (_) => TransactionsCubit(_Transactions())),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: dark ? AppTheme.dark() : AppTheme.light(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tap(find.text('Бюджеты'));
      expect(find.byType(BudgetsPage), findsOneWidget);
      await tap(find.byTooltip('Добавить бюджет'));
      final dates = find.byType(DateSelector);
      expect(dates, findsNWidgets(2));
      final start = tester.getCenter(dates.first);
      final end = tester.getCenter(dates.last);
      expect(start.dy, end.dy);
      final chevrons = find.byType(AppTrailingChevron);
      expect(chevrons, findsNWidgets(2));
      for (final field in [dates.first, dates.last]) {
        final arrow = find.descendant(of: field, matching: chevrons);
        expect(
          tester.getTopRight(arrow).dx,
          tester.getTopRight(field).dx - AppSpacings.space8,
        );
      }
      expect(tester.getCenter(find.text('-')), (start + end) / 2);
      await tap(dates.first);
      expect(find.text('Начало бюджета'), findsOneWidget);
      await tap(find.text('Отмена'));
      await tap(dates.last);
      expect(find.text('Конец бюджета'), findsOneWidget);
      await tap(find.text('Отмена'));
      await tap(find.text('Создать бюджет'));
      expect(find.text('Выберите хотя бы одну категорию'), findsOneWidget);
      const name = 'План расходов на продукты и спорт для всей семьи';
      await tester.enterText(find.byType(EditableText).first, name);
      await tester.enterText(find.byType(EditableText).last, '999999999999,99');
      await tap(find.text('Еда'));
      await tap(find.text('Спорт'));
      await tap(find.text('Создать бюджет'));
      expect(find.textContaining('Не удалось сохранить'), findsOneWidget);
      await tap(find.text('Создать бюджет'));
      await tap(find.text('Завершённые'));
      expect(find.text('Нет завершённых бюджетов'), findsOneWidget);
      await tap(find.text('Активные'));
      expect(
        find.textContaining(RegExp(r'\d{2}\.\d{2}\.\d{2} – ')),
        findsOneWidget,
      );
      await tap(find.text(name));
      final period = find.textContaining(
        RegExp(r'\d{2}\.\d{2}\.\d{4} – \d{2}\.\d{2}\.\d{4}'),
      );
      expect(
        find.descendant(of: find.byType(AppBar), matching: period),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(period).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('Бюджет')).dy),
      );
      expect(find.textContaining(' – '), findsOneWidget);
      final count = find.text('0');
      expect(tester.getTopRight(count).dx, 320 - 2 * 16);
      expect(
        tester.widget<Text>(count).style?.color,
        Theme.of(tester.element(count)).colorScheme.onSurfaceVariant,
      );
      expect(find.text('Еда · Спорт'), findsOneWidget);
      await tap(find.byTooltip('Редактировать бюджет'));
      await tester.enterText(find.byType(EditableText).first, 'Покупки');
      await tap(find.text('Сохранить'));
      expect(find.text('Покупки'), findsOneWidget);
      await tap(find.byTooltip('Редактировать бюджет'));
      await tap(find.byTooltip('Удалить бюджет'));
      await tap(find.text('Удалить'));
      expect(find.text('Создать первый бюджет'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ServicesPage), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
