import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/category/data/category_repository_impl.dart';
import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'imports categories once and preserves edits and order across reopening',
    () async {
      SharedPreferences.setMockInitialValues({
        'categories': [
          '{"name":"Мой спорт","type":"expenses","iconAsset":"assets/icons/lucide/goal.svg","color":"rose"}',
          '{"name":"Подработка","type":"income","iconAsset":"assets/icons/lucide/banknote.svg","color":"blue"}',
          '{"name":"Моя еда","type":"expenses","iconAsset":"assets/icons/lucide/utensils.svg","color":"sand"}',
        ],
      });
      final preferences = await SharedPreferences.getInstance();
      final directory = await Directory.systemTemp.createTemp(
        'woolet_categories_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/woolet.sqlite');

      final firstDatabase = AppDatabase(NativeDatabase(file));
      late String customId;
      late List<String> savedExpenseOrder;
      late List<String> savedIncomeOrder;

      try {
        final repository = CategoryRepositoryImpl(
          CategoryLocalDataSource(firstDatabase.categoryDao, preferences),
        );
        final initial = await repository.watchCategories().first;
        final expenses = _group(initial, CategoryType.expenses);
        final income = _group(initial, CategoryType.income);

        expect(expenses, hasLength(11));
        expect(income, hasLength(4));
        expect(expenses.take(2).map((category) => category.name), [
          'Мой спорт',
          'Моя еда',
        ]);
        expect(income.first.name, 'Подработка');
        expect(expenses.first.iconKey, 'goal');
        expect(expenses.first.colorKey, 'rose');

        final expenseOther = expenses.singleWhere(
          (item) => item.name == 'Другое',
        );
        final incomeOther = income.singleWhere((item) => item.name == 'Другое');
        expect(expenseOther.id, isNot(incomeOther.id));
        expect(expenseOther.iconKey, 'ellipsis');
        expect(incomeOther.iconKey, 'ellipsis');

        customId = expenses.first.id;
        final edited = repository.watchCategories().firstWhere(
          (items) => items.any(
            (item) => item.id == expenseOther.id && item.name == 'Разное',
          ),
        );
        await repository.update(expenseOther.id, (
          name: 'Разное',
          iconKey: 'heart',
          colorKey: 'green',
        ));
        await edited;
        await repository.move(expenseOther.id, CategoryMove.up);
        await repository.add(CategoryType.expenses, (
          name: 'Книги',
          iconKey: 'goal',
          colorKey: 'orange',
        ));
        final changed = await repository.watchCategories().first;
        final changedExpenses = _group(changed, CategoryType.expenses);
        expect(changedExpenses.first.name, 'Книги');
        expect(changedExpenses[changedExpenses.length - 2].id, expenseOther.id);
        savedExpenseOrder = changedExpenses
            .map((category) => category.id)
            .toList();
        savedIncomeOrder = income.map((category) => category.id).toList();
      } finally {
        await firstDatabase.close();
      }

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final categories = await CategoryRepositoryImpl(
        CategoryLocalDataSource(reopened.categoryDao, preferences),
      ).watchCategories().first;
      expect(
        _group(categories, CategoryType.expenses).map((item) => item.id),
        savedExpenseOrder,
      );
      expect(
        _group(categories, CategoryType.income).map((item) => item.id),
        savedIncomeOrder,
      );
      expect(
        categories.singleWhere((item) => item.id == customId).name,
        'Мой спорт',
      );
      final renamed = categories.singleWhere((item) => item.name == 'Разное');
      expect(renamed.iconKey, 'heart');
      expect(renamed.colorKey, 'green');
    },
  );

  test('a failed import rolls back and can be retried', () async {
    const valid =
        '{"name":"Еда дома","type":"expenses","iconAsset":"assets/icons/lucide/utensils.svg","color":"peach"}';
    SharedPreferences.setMockInitialValues({
      'categories': [valid, 'invalid'],
    });
    final preferences = await SharedPreferences.getInstance();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = CategoryRepositoryImpl(
      CategoryLocalDataSource(database.categoryDao, preferences),
    );

    await expectLater(
      repository.watchCategories().first,
      throwsFormatException,
    );
    expect(await database.select(database.categories).get(), isEmpty);

    await preferences.setStringList('categories', [valid]);
    final restored = await repository.watchCategories().first;
    expect(restored, hasLength(13));
    expect(restored.where((item) => item.name == 'Еда дома'), hasLength(1));
  });
}

List<Category> _group(List<Category> categories, CategoryType type) =>
    categories.where((item) => item.type == type).toList();
