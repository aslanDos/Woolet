import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:woolet/features/category/models/category.dart';

/// Stores the categories created by the user.
class CategoriesCubit extends Cubit<List<Category>> {
  CategoriesCubit(this._preferences) : super(_load(_preferences));

  static const _key = 'categories';
  final SharedPreferences _preferences;
  bool _saving = false;

  static List<Category> _load(SharedPreferences preferences) {
    final records = preferences.getStringList(_key);
    if (records == null) return const [];
    return List.unmodifiable(
      records.map(
        (record) =>
            Category.fromJson(jsonDecode(record) as Map<String, dynamic>),
      ),
    );
  }

  Future<void> add(Category category) async {
    if (_saving) throw StateError('A category is already being saved');
    _saving = true;
    try {
      final updated = List<Category>.unmodifiable([category, ...state]);
      final saved = await _preferences.setStringList(
        _key,
        updated.map((item) => jsonEncode(item.toJson())).toList(),
      );
      if (!saved) throw StateError('Could not save categories');
      if (!isClosed) emit(updated);
    } finally {
      _saving = false;
    }
  }
}
