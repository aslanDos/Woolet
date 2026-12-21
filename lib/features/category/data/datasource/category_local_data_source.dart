import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/category/data/datasource/default_categories.dart';
import 'package:woolet/features/category/data/models/category_dao.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';

class CategoryLocalDataSource {
  CategoryLocalDataSource(this._dao, this._preferences);

  static const _catalogMigration = 'initial-category-catalog';
  static const _uuid = Uuid();

  final CategoryDao _dao;
  final SharedPreferences _preferences;

  Future<void> delete(String id) => _dao.deleteCategory(id);

  Stream<List<CategoryRow>> watchCategories() async* {
    await _dao.initializeCatalog(_catalogMigration, _initialCatalog);
    yield* _dao.watchCategories();
  }

  Future<void> add(CategoryType type, CategoryDetails details) =>
      _dao.add(_uuid.v4(), type, details);

  Future<void> update(String id, CategoryDetails details) =>
      _dao.updateCategory(id, details);

  Future<void> move(String id, CategoryMove direction) =>
      _dao.move(id, direction);

  Iterable<CategoriesCompanion> _initialCatalog() sync* {
    final legacy = _preferences.getStringList('categories') ?? const [];
    final firstPosition = <CategoryType, int>{};

    for (final record in legacy) {
      final json = jsonDecode(record) as Map<String, dynamic>;
      final type = CategoryType.values.byName(json['type'] as String);
      final position = firstPosition[type] ?? 0;
      final asset = json['iconAsset'] as String;
      final iconKey = asset.split('/').last.replaceFirst(RegExp(r'\.svg$'), '');
      yield CategoriesCompanion.insert(
        id: _uuid.v4(),
        type: type,
        name: json['name'] as String,
        iconKey: iconKey,
        colorKey: json['color'] as String,
        sortOrder: position,
      );
      firstPosition[type] = position + 1;
    }
    yield* defaultCategories(firstPosition);
  }
}
