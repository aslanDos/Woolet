import 'package:drift/drift.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/budget/data/models/budgets_table.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/category/domain/category.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [Budgets, BudgetCategories])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.attachedDatabase);

  Stream<Map<BudgetRow, List<String>>> watchBudgets() {
    final query =
        select(budgets).join([
          innerJoin(
            budgetCategories,
            budgetCategories.budgetId.equalsExp(budgets.id),
          ),
        ])..orderBy([
          OrderingTerm.desc(budgets.id),
          OrderingTerm.asc(budgetCategories.position),
        ]);
    return query.watch().map((rows) {
      final groups = <BudgetRow, List<String>>{};
      for (final row in rows) {
        final budget = row.readTable(budgets);
        (groups[budget] ??= []).add(row.readTable(budgetCategories).categoryId);
      }
      return groups;
    });
  }

  Future<void> save(BudgetDetails details, {int? id}) => transaction(() async {
    final ids = details.categoryIds;
    String date(DateTime value) => value.toIso8601String().split('T').first;
    final start = date(details.start);
    final end = date(details.end);
    if (details.name.trim().isEmpty ||
        details.limitMinor <= 0 ||
        details.limitMinor > 99999999999999 ||
        ids.isEmpty ||
        start.compareTo(end) > 0) {
      throw ArgumentError('Invalid budget');
    }
    final categories = attachedDatabase.categories;
    final matches =
        await (select(categories)..where(
              (c) => c.id.isIn(ids) & c.type.equalsValue(CategoryType.expenses),
            ))
            .get();
    if (matches.length != ids.length) {
      throw ArgumentError('Invalid expense categories');
    }

    final row = BudgetsCompanion.insert(
      name: details.name.trim(),
      limitMinor: details.limitMinor,
      startDate: start,
      endDate: end,
    );
    final int key;
    if (id == null) {
      key = await into(budgets).insert(row);
    } else {
      key = id;
      final count = await (update(
        budgets,
      )..where((b) => b.id.equals(id))).write(row);
      if (count != 1) throw StateError('Budget not found');
      await _unlink(id);
    }
    await batch(
      (batch) => batch.insertAll(budgetCategories, [
        for (final (index, category) in ids.indexed)
          BudgetCategoriesCompanion.insert(
            budgetId: key,
            categoryId: category,
            position: index,
          ),
      ]),
    );
  });

  Future<int> _unlink(int id) => (delete(
    budgetCategories,
  )..where((link) => link.budgetId.equals(id))).go();

  Future<void> deleteBudget(int id) => transaction(() async {
    await _unlink(id);
    await (delete(budgets)..where((b) => b.id.equals(id))).go();
  });
}
