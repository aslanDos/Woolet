import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/domain/transaction_repository.dart';

enum TransactionsStatus { loading, ready, failed }

typedef TransactionsState = ({
  TransactionsStatus status,
  List<Transaction> transactions,
});

class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit(this._repository)
    : super((status: TransactionsStatus.loading, transactions: const [])) {
    _subscribe();
  }

  final TransactionRepository _repository;
  StreamSubscription<List<Transaction>>? _subscription;

  void _subscribe() {
    _subscription = _repository.watchTransactions().listen(
      (transactions) =>
          emit((status: TransactionsStatus.ready, transactions: transactions)),
      onError: (Object error, StackTrace stack) {
        addError(error, stack);
        emit((
          status: TransactionsStatus.failed,
          transactions: state.transactions,
        ));
      },
    );
  }

  Future<void> retry() async {
    if (state.status != TransactionsStatus.failed) return;
    emit((
      status: TransactionsStatus.loading,
      transactions: state.transactions,
    ));
    await _subscription?.cancel();
    if (!isClosed) _subscribe();
  }

  Future<void> add(TransactionDetails details) => _repository.add(details);

  Future<void> update(int id, TransactionDetails details) =>
      _repository.update(id, details);

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    final closing = super.close();
    await cancellation;
    await closing;
  }

  Future<void> delete(int id) => _repository.delete(id);
}
