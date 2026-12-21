import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/transaction/data/models/transaction_dao.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

class TransactionLocalDataSource {
  TransactionLocalDataSource(this._dao);

  final TransactionDao _dao;

  Future<void> delete(int id) => _dao.deleteTransaction(id);

  Stream<List<TransactionRow>> watchTransactions() => _dao.watchTransactions();

  Future<void> save(TransactionDetails details, {int? id}) =>
      _dao.save(details, id: id);
}
