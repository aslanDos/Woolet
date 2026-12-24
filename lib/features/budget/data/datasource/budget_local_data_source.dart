import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/budget/data/models/budget_dao.dart';
import 'package:woolet/features/budget/domain/budget.dart';

class BudgetLocalDataSource {
  BudgetLocalDataSource(this._dao);
  final BudgetDao _dao;

  Stream<Map<BudgetRow, List<String>>> watchBudgets() => _dao.watchBudgets();
  Future<void> save(BudgetDetails details, {int? id}) =>
      _dao.save(details, id: id);
  Future<void> delete(int id) => _dao.deleteBudget(id);
}
