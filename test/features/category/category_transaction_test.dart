import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/account/state/accounts_cubit.dart';
import 'package:woolet/features/category/data/drift_category_repository.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';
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
      final repository = DriftCategoryRepository(database, preferences);
      late CategoriesCubit categories;
      await tester.runAsync(() async {
        categories = CategoriesCubit(repository);
        await categories.stream.firstWhere(
          (state) => state.status == CategoriesStatus.ready,
        );
      });
      addTearDown(categories.close);
      final accounts = AccountsCubit(preferences);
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
