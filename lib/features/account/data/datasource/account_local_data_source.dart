import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/account/data/models/account_dao.dart';
import 'package:woolet/features/account/domain/account.dart';

class AccountLocalDataSource {
  AccountLocalDataSource(this._dao, this._preferences);

  static const _migrationId = 'initial-accounts';
  final AccountDao _dao;
  final SharedPreferences _preferences;

  Future<void> delete(int id) => _dao.deleteAccount(id);

  Stream<List<AccountRow>> watchAccounts() async* {
    await _dao.importAccounts(_migrationId, _readLegacyAccounts);
    yield* _dao.watchAccounts();
  }

  Future<void> add(AccountDetails details) async {
    await _dao.importAccounts(_migrationId, _readLegacyAccounts);
    await _dao.add(details);
  }

  Future<void> update(int id, AccountDetails details) =>
      _dao.updateAccount(id, details);

  Iterable<AccountDetails> _readLegacyAccounts() {
    final records = _preferences.getStringList('accounts') ?? const [];
    final accounts = records.map((record) {
      final json = jsonDecode(record) as Map<String, dynamic>;
      return (
        name: json['name'] as String,
        type: AccountType.values.byName(json['type'] as String),
        currency: AccountCurrency.values.byName(json['currency'] as String),
        balanceMinor: json['balanceMinor'] as int,
        colorKey: json['color'] as String,
        note: json['note'] as String? ?? '',
      );
    }).toList();
    // The old app prepended new accounts and persisted all five sample rows.
    // Match the complete suffix so individual lookalikes are kept.
    final oldestFirst = accounts.reversed;
    final hasSampleSuffix =
        accounts.length >= _legacySampleSuffix.length &&
        _legacySampleSuffix.indexed.every(
          (entry) => accounts[accounts.length - 1 - entry.$1] == entry.$2,
        );
    return hasSampleSuffix
        ? oldestFirst.skip(_legacySampleSuffix.length)
        : oldestFirst;
  }
}

const _legacySampleSuffix = <AccountDetails>[
  (
    name: 'USD Wallet',
    type: AccountType.cash,
    currency: AccountCurrency.usd,
    balanceMinor: 25000,
    colorKey: 'green',
    note: '',
  ),
  (
    name: 'Накопительный',
    type: AccountType.savings,
    currency: AccountCurrency.kzt,
    balanceMinor: 10600000,
    colorKey: 'rose',
    note: '',
  ),
  (
    name: 'Наличные',
    type: AccountType.cash,
    currency: AccountCurrency.kzt,
    balanceMinor: 5630000,
    colorKey: 'peach',
    note: '',
  ),
  (
    name: 'Freedom Card',
    type: AccountType.card,
    currency: AccountCurrency.kzt,
    balanceMinor: 2740000,
    colorKey: 'blue',
    note: '',
  ),
  (
    name: 'Основной счёт',
    type: AccountType.card,
    currency: AccountCurrency.kzt,
    balanceMinor: 32000000,
    colorKey: 'blue',
    note: '',
  ),
];
