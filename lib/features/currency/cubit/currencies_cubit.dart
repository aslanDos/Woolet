import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/currency/domain/currency.dart';
import 'package:woolet/features/currency/domain/currency_repository.dart';

enum CurrenciesStatus { loading, ready, failed }

typedef CurrenciesState = ({
  CurrenciesStatus status,
  List<Currency> currencies,
});

class CurrenciesCubit extends Cubit<CurrenciesState> {
  CurrenciesCubit(this._repository) : super(_loading) {
    load();
  }

  static const CurrenciesState _loading = (
    status: CurrenciesStatus.loading,
    currencies: [],
  );
  final CurrencyRepository _repository;

  Future<void> load() async {
    emit(_loading);
    try {
      final currencies = await _repository.load();
      if (isClosed) return;
      emit((status: CurrenciesStatus.ready, currencies: currencies));
    } catch (_) {
      if (isClosed) return;
      emit((status: CurrenciesStatus.failed, currencies: const []));
    }
  }
}
