import 'package:woolet/features/account/domain/account.dart';

abstract interface class AccountRepository {
  Stream<List<Account>> watchAccounts();
  Future<void> add(AccountDetails details);
  Future<void> update(int id, AccountDetails details);

  Future<void> delete(int id);
}
