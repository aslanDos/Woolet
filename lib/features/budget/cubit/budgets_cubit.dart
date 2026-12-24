import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/budget/domain/budget_repository.dart';

enum BudgetsStatus { loading, ready, failed }

typedef BudgetsState = ({BudgetsStatus status, List<Budget> budgets});

class BudgetsCubit extends Cubit<BudgetsState> {
  BudgetsCubit(this._repository)
    : super((status: BudgetsStatus.loading, budgets: const [])) {
    _subscribe();
  }

  final BudgetRepository _repository;
  StreamSubscription<List<Budget>>? _subscription;

  void _subscribe() {
    _subscription = _repository.watchBudgets().listen(
      (budgets) => emit((status: BudgetsStatus.ready, budgets: budgets)),
      onError: (Object error, StackTrace stack) {
        addError(error, stack);
        emit((status: BudgetsStatus.failed, budgets: state.budgets));
      },
    );
  }

  Future<void> retry() async {
    if (state.status != BudgetsStatus.failed) return;
    emit((status: BudgetsStatus.loading, budgets: state.budgets));
    await _subscription?.cancel();
    if (!isClosed) _subscribe();
  }

  Future<void> add(BudgetDetails details) => _repository.save(details);

  Future<void> update(int id, BudgetDetails details) =>
      _repository.save(details, id: id);

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    final closing = super.close();
    await cancellation;
    await closing;
  }

  Future<void> delete(int id) => _repository.delete(id);
}
