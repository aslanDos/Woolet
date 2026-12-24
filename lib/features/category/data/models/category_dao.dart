import 'package:drift/drift.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/category/data/models/categories_table.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';
import 'package:woolet/shared/domain/record_in_use.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories, CompletedDataMigrations])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.attachedDatabase);

  Future<void> initializeCatalog(
    String migrationId,
    Iterable<CategoriesCompanion> Function() catalog,
  ) => transaction(() async {
    final completed = await (select(
      completedDataMigrations,
    )..where((row) => row.id.equals(migrationId))).getSingleOrNull();
    if (completed != null) return;

    await batch((batch) => batch.insertAll(categories, catalog()));
    await into(completedDataMigrations)
        .insert(CompletedDataMigrationsCompanion.insert(id: migrationId));
  });

  Stream<List<CategoryRow>> watchCategories() => (select(
    categories,
  )..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])).watch();

  Future<void> add(String id, CategoryType type, CategoryDetails details) =>
      transaction(() async {
        final table = categories;
        final first =
            await (select(table)
                  ..where((row) => row.type.equalsValue(type))
                  ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])
                  ..limit(1))
                .getSingleOrNull();
        await into(table).insert(
          CategoriesCompanion.insert(
            id: id,
            type: type,
            name: details.name,
            iconKey: details.iconKey,
            colorKey: details.colorKey,
            sortOrder: first == null ? 0 : first.sortOrder - 1,
          ),
        );
      });

  Future<void> updateCategory(String id, CategoryDetails details) async {
    final count = await (update(categories)..where((row) => row.id.equals(id)))
        .write(
          CategoriesCompanion(
            name: Value(details.name),
            iconKey: Value(details.iconKey),
            colorKey: Value(details.colorKey),
          ),
        );
    if (count != 1) throw StateError('Category not found: $id');
  }

  Future<void> move(String id, CategoryMove direction) => transaction(() async {
    final table = categories;
    final current = await (select(
      table,
    )..where((row) => row.id.equals(id))).getSingle();
    final up = direction == CategoryMove.up;
    final adjacent =
        await (select(table)
              ..where(
                (row) =>
                    row.type.equalsValue(current.type) &
                    (up
                        ? row.sortOrder.isSmallerThanValue(current.sortOrder)
                        : row.sortOrder.isBiggerThanValue(current.sortOrder)),
              )
              ..orderBy([
                (row) => up
                    ? OrderingTerm.desc(row.sortOrder)
                    : OrderingTerm.asc(row.sortOrder),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (adjacent == null) return;

    await (update(table)..where((row) => row.id.equals(id))).write(
      CategoriesCompanion(sortOrder: Value(adjacent.sortOrder)),
    );
    await (update(table)..where((row) => row.id.equals(adjacent.id))).write(
      CategoriesCompanion(sortOrder: Value(current.sortOrder)),
    );
  });

  Future<void> deleteCategory(String id) async {
    final linked = select(attachedDatabase.transactions)
      ..where((row) => row.categoryId.equals(id));
    final budgetLinks = select(attachedDatabase.budgetCategories)
      ..where((row) => row.categoryId.equals(id));
    final query = delete(categories)
      ..where(
        (row) =>
            row.id.equals(id) &
            notExistsQuery(linked) &
            notExistsQuery(budgetLinks),
      );
    if (await query.go() == 0) {
      throw RecordInUse(
        byBudget: (await (budgetLinks..limit(1)).get()).isNotEmpty,
      );
    }
  }
}
