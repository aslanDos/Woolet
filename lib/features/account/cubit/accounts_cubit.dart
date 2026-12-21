import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/domain/account_repository.dart';

enum AccountsStatus { loading, ready, failed }

typedef AccountsState = ({AccountsStatus status, List<Account> accounts});

class AccountsCubit extends Cubit<AccountsState> {
  AccountsCubit(this._repository)
    : super((status: AccountsStatus.loading, accounts: const [])) {
    _subscribe();
  }

  final AccountRepository _repository;
  StreamSubscription<List<Account>>? _subscription;

  void _subscribe() {
    _subscription = _repository.watchAccounts().listen(
      (accounts) => emit((status: AccountsStatus.ready, accounts: accounts)),
      onError: (Object error, StackTrace stack) {
        addError(error, stack);
        emit((status: AccountsStatus.failed, accounts: state.accounts));
      },
    );
  }

  Future<void> retry() async {
    if (state.status != AccountsStatus.failed) return;
    emit((status: AccountsStatus.loading, accounts: state.accounts));
    await _subscription?.cancel();
    if (!isClosed) _subscribe();
  }

  Future<void> add(AccountDetails details) => _repository.add(details);

  Future<void> update(int id, AccountDetails details) =>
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
