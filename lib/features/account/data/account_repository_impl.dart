import 'package:woolet/features/account/data/datasource/account_local_data_source.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/domain/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this._localDataSource);

  final AccountLocalDataSource _localDataSource;

  @override
  Stream<List<Account>> watchAccounts() => _localDataSource.watchAccounts().map(
    (rows) => List.unmodifiable(
      rows.map(
        (row) => Account(
          id: row.id,
          name: row.name,
          type: row.type,
          currency: row.currency,
          balanceMinor: row.balanceMinor,
          colorKey: row.colorKey,
          note: row.note,
        ),
      ),
    ),
  );

  @override
  Future<void> add(AccountDetails details) => _localDataSource.add(details);

  @override
  Future<void> update(int id, AccountDetails details) =>
      _localDataSource.update(id, details);

  @override
  Future<void> delete(int id) => _localDataSource.delete(id);
}
