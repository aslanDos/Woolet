import 'package:woolet/features/category/data/datasource/category_local_data_source.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._localDataSource);

  final CategoryLocalDataSource _localDataSource;

  @override
  Stream<List<Category>> watchCategories() =>
      _localDataSource.watchCategories().map(
        (rows) => List.unmodifiable(
          rows.map(
            (row) => Category(
              id: row.id,
              type: row.type,
              name: row.name,
              iconKey: row.iconKey,
              colorKey: row.colorKey,
            ),
          ),
        ),
      );

  @override
  Future<void> add(CategoryType type, CategoryDetails details) =>
      _localDataSource.add(type, details);

  @override
  Future<void> update(String id, CategoryDetails details) =>
      _localDataSource.update(id, details);

  @override
  Future<void> move(String id, CategoryMove direction) =>
      _localDataSource.move(id, direction);

  @override
  Future<void> delete(String id) => _localDataSource.delete(id);
}
