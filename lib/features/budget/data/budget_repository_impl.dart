import 'package:woolet/features/budget/data/datasource/budget_local_data_source.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/budget/domain/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._source);
  final BudgetLocalDataSource _source;

  @override
  Stream<List<Budget>> watchBudgets() => _source.watchBudgets().map(
    (rows) => List.unmodifiable(
      rows.entries.map((entry) {
        final row = entry.key;
        return Budget(
          id: row.id,
          details: BudgetDetails(
            name: row.name,
            limitMinor: row.limitMinor,
            start: DateTime.parse(row.startDate),
            end: DateTime.parse(row.endDate),
            categoryIds: entry.value,
          ),
        );
      }),
    ),
  );

  @override
  Future<void> save(BudgetDetails details, {int? id}) =>
      _source.save(details, id: id);
  @override
  Future<void> delete(int id) => _source.delete(id);
}
