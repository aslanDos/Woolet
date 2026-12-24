import 'package:drift/drift.dart';
import 'package:woolet/features/category/data/models/categories_table.dart';

@DataClassName('BudgetRow')
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get limitMinor => integer()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
}

class BudgetCategories extends Table {
  IntColumn get budgetId => integer().references(Budgets, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {budgetId, categoryId};
}
