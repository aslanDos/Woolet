import 'package:woolet/features/budget/domain/budget.dart';

abstract interface class BudgetRepository {
  Stream<List<Budget>> watchBudgets();
  Future<void> save(BudgetDetails details, {int? id});
  Future<void> delete(int id);
}
