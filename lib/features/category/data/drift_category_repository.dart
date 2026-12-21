import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/category/data/default_categories.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._database, this._preferences);

  static const _catalogMigration = 'initial-category-catalog';
  static const _uuid = Uuid();

  final AppDatabase _database;
  final SharedPreferences _preferences;

  Future<void> _initialize() => _database.transaction(() async {
    final migrations = _database.completedDataMigrations;
    final completed = await (_database.select(
      migrations,
    )..where((row) => row.id.equals(_catalogMigration))).getSingleOrNull();
    if (completed != null) return;

    final legacy = _preferences.getStringList('categories') ?? const [];
    final firstPosition = <CategoryType, int>{};

    for (final record in legacy) {
      final json = jsonDecode(record) as Map<String, dynamic>;
      final type = CategoryType.values.byName(json['type'] as String);
      final position = firstPosition[type] ?? 0;
      final asset = json['iconAsset'] as String;
      final iconKey = asset.split('/').last.replaceFirst(RegExp(r'\.svg$'), '');
      await _database
          .into(_database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: _uuid.v4(),
              type: type,
              name: json['name'] as String,
              iconKey: iconKey,
              colorKey: json['color'] as String,
              sortOrder: position,
            ),
          );
      firstPosition[type] = position + 1;
    }
    await seedDefaultCategories(_database, firstPosition);
    await _database
        .into(migrations)
        .insert(CompletedDataMigrationsCompanion.insert(id: _catalogMigration));
  });

  @override
  Stream<List<Category>> watchCategories() async* {
    await _initialize();
    final query = _database.select(_database.categories)
      ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)]);
    yield* query.watch().map(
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
  }

  @override
  Future<void> add(CategoryType type, CategoryDetails details) =>
      _database.transaction(() async {
        final table = _database.categories;
        final first =
            await (_database.select(table)
                  ..where((row) => row.type.equalsValue(type))
                  ..orderBy([(row) => OrderingTerm.asc(row.sortOrder)])
                  ..limit(1))
                .getSingleOrNull();
        await _database
            .into(table)
            .insert(
              CategoriesCompanion.insert(
                id: _uuid.v4(),
                type: type,
                name: details.name,
                iconKey: details.iconKey,
                colorKey: details.colorKey,
                sortOrder: first == null ? 0 : first.sortOrder - 1,
              ),
            );
      });

  @override
  Future<void> update(String id, CategoryDetails details) async {
    final count =
        await (_database.update(
          _database.categories,
        )..where((row) => row.id.equals(id))).write(
          CategoriesCompanion(
            name: Value(details.name),
            iconKey: Value(details.iconKey),
            colorKey: Value(details.colorKey),
          ),
        );
    if (count != 1) throw StateError('Category not found: $id');
  }

  @override
  Future<void> move(String id, CategoryMove direction) => _database.transaction(
    () async {
      final table = _database.categories;
      final current = await (_database.select(
        table,
      )..where((row) => row.id.equals(id))).getSingle();
      final up = direction == CategoryMove.up;
      final adjacent =
          await (_database.select(table)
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

      await (_database.update(table)..where((row) => row.id.equals(id))).write(
        CategoriesCompanion(sortOrder: Value(adjacent.sortOrder)),
      );
      await (_database.update(table)
            ..where((row) => row.id.equals(adjacent.id)))
          .write(CategoriesCompanion(sortOrder: Value(current.sortOrder)));
    },
  );
}
