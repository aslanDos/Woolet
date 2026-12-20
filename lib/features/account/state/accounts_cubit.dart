import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/features/account/data/demo_accounts.dart';
import 'package:woolet/features/account/models/account.dart';

class AccountsCubit extends Cubit<List<Account>> {
  AccountsCubit(this._preferences) : super(_load(_preferences));

  static const _key = 'accounts';
  final SharedPreferences _preferences;
  bool _saving = false;

  static List<Account> _load(SharedPreferences preferences) {
    final records = preferences.getStringList(_key);
    if (records == null) return demoAccounts;
    return List.unmodifiable(
      records.map(
        (record) =>
            Account.fromJson(jsonDecode(record) as Map<String, dynamic>),
      ),
    );
  }

  Future<void> add(Account account) async {
    if (_saving) throw StateError('An account is already being saved');
    _saving = true;
    try {
      final updated = List<Account>.unmodifiable([account, ...state]);
      final saved = await _preferences.setStringList(
        _key,
        updated.map((item) => jsonEncode(item.toJson())).toList(),
      );
      if (!saved) throw StateError('Could not save accounts');
      if (!isClosed) emit(updated);
    } finally {
      _saving = false;
    }
  }
}
