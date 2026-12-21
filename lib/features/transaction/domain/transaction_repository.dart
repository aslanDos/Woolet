import 'package:woolet/features/transaction/domain/transaction.dart';

abstract interface class TransactionRepository {
  Stream<List<Transaction>> watchTransactions();
  Future<void> add(TransactionDetails details);
  Future<void> update(int id, TransactionDetails details);

  Future<void> delete(int id);
}
