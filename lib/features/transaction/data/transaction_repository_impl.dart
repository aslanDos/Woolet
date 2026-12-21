import 'package:woolet/features/transaction/data/datasource/transaction_local_data_source.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/domain/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._localDataSource);

  final TransactionLocalDataSource _localDataSource;

  @override
  Stream<List<Transaction>> watchTransactions() =>
      _localDataSource.watchTransactions().map(
        (rows) => List.unmodifiable(
          rows.map(
            (row) => Transaction(
              id: row.id,
              details: TransactionDetails(
                type: row.type,
                amountMinor: row.amountMinor,
                accountId: row.accountId,
                currency: row.currency,
                destinationAccountId: row.destinationAccountId,
                destinationAmountMinor: row.destinationAmountMinor,
                categoryId: row.categoryId,
                date: DateTime.parse(row.date),
                note: row.note,
              ),
            ),
          ),
        ),
      );

  @override
  Future<void> add(TransactionDetails details) =>
      _localDataSource.save(details);

  @override
  Future<void> update(int id, TransactionDetails details) =>
      _localDataSource.save(details, id: id);

  @override
  Future<void> delete(int id) => _localDataSource.delete(id);
}
