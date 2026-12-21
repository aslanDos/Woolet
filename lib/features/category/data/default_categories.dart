import 'package:woolet/app/database/app_database.dart';
import 'package:woolet/features/category/domain/category.dart';

typedef _DefaultCategory = ({
  String id,
  String name,
  String iconKey,
  String colorKey,
});

const _expenses = <_DefaultCategory>[
  (id: 'food', name: 'Еда', iconKey: 'utensils', colorKey: 'peach'),
  (id: 'transport', name: 'Транспорт', iconKey: 'car-front', colorKey: 'blue'),
  (id: 'housing', name: 'Жильё', iconKey: 'house', colorKey: 'peach'),
  (id: 'shopping', name: 'Покупки', iconKey: 'shopping-bag', colorKey: 'rose'),
  (id: 'sport', name: 'Спорт', iconKey: 'dumbbell', colorKey: 'sand'),
  (id: 'health', name: 'Здоровье', iconKey: 'heart', colorKey: 'green'),
  (
    id: 'entertainment',
    name: 'Развлечения',
    iconKey: 'gamepad-2',
    colorKey: 'peach',
  ),
  (
    id: 'subscriptions',
    name: 'Подписки',
    iconKey: 'square-play',
    colorKey: 'blue',
  ),
  (id: 'other', name: 'Другое', iconKey: 'ellipsis', colorKey: 'sand'),
];

const _income = <_DefaultCategory>[
  (id: 'salary', name: 'Зарплата', iconKey: 'banknote', colorKey: 'green'),
  (id: 'gifts', name: 'Подарки', iconKey: 'gift', colorKey: 'peach'),
  (id: 'other', name: 'Другое', iconKey: 'ellipsis', colorKey: 'sand'),
];

/// Inserts the starter catalog inside the caller's initialization transaction.
Future<void> seedDefaultCategories(
  AppDatabase database,
  Map<CategoryType, int> firstPosition,
) => database.batch((batch) {
  for (final (type, defaults) in [
    (CategoryType.expenses, _expenses),
    (CategoryType.income, _income),
  ]) {
    batch.insertAll(database.categories, [
      for (final (index, category) in defaults.indexed)
        CategoriesCompanion.insert(
          id: 'default:${type.name}:${category.id}',
          type: type,
          name: category.name,
          iconKey: category.iconKey,
          colorKey: category.colorKey,
          sortOrder: (firstPosition[type] ?? 0) + index,
        ),
    ]);
  }
});
