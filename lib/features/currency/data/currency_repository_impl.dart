import 'package:woolet/features/currency/data/datasource/currency_local_data_source.dart';
import 'package:woolet/features/currency/domain/currency.dart';
import 'package:woolet/features/currency/domain/currency_repository.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  const CurrencyRepositoryImpl(this._source);
  final CurrencyLocalDataSource _source;

  @override
  Future<List<Currency>> load() async {
    final rows = await _source.load();
    return List.unmodifiable(
      rows.map(
        (row) => Currency(
          name: row['name'] as String,
          code: row['code'] as String,
          symbol: row['symbol'] as String,
        ),
      ),
    );
  }
}
