import 'package:woolet/app/theme/app_palette.dart';

enum CategoryType {
  expenses('Расходы'),
  income('Доходы');

  const CategoryType(this.label);

  final String label;
}

class Category {
  const Category({
    required this.name,
    required this.type,
    required this.iconAsset,
    required this.color,
  });

  final String name;
  final CategoryType type;
  final String iconAsset;
  final AppPaletteColor color;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    name: json['name'] as String,
    type: CategoryType.values.byName(json['type'] as String),
    iconAsset: json['iconAsset'] as String,
    color: AppPaletteColor.values.byName(json['color'] as String),
  );

  Map<String, Object> toJson() => {
    'name': name,
    'type': type.name,
    'iconAsset': iconAsset,
    'color': color.name,
  };
}
