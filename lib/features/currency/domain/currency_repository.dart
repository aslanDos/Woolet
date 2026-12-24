import 'package:woolet/features/currency/domain/currency.dart';

abstract interface class CurrencyRepository {
  Future<List<Currency>> load();
}
