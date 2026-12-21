import 'package:woolet/features/category/domain/category.dart';

enum CategoryMove { up, down }

abstract interface class CategoryRepository {
  Stream<List<Category>> watchCategories();
  Future<void> add(CategoryType type, CategoryDetails details);
  Future<void> update(String id, CategoryDetails details);
  Future<void> move(String id, CategoryMove direction);

  Future<void> delete(String id);
}
