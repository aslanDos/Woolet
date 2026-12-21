import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/shared/icons/app_icons.dart';

const categoryIcons = {
  'utensils': (asset: AppIcons.utensils, label: 'Еда'),
  'car-front': (asset: AppIcons.carFront, label: 'Транспорт'),
  'house': (asset: AppIcons.house, label: 'Жильё'),
  'shopping-bag': (asset: AppIcons.shoppingBag, label: 'Покупки'),
  'dumbbell': (asset: AppIcons.dumbbell, label: 'Спорт'),
  'heart': (asset: AppIcons.heart, label: 'Здоровье'),
  'gamepad-2': (asset: AppIcons.gamepad, label: 'Развлечения'),
  'square-play': (asset: AppIcons.squarePlay, label: 'Подписки'),
  'banknote': (asset: AppIcons.banknote, label: 'Деньги'),
  'gift': (asset: AppIcons.gift, label: 'Подарок'),
  'goal': (asset: AppIcons.goal, label: 'Цель'),
  'ellipsis': (asset: AppIcons.ellipsis, label: 'Другое'),
};

extension CategoryStyle on Category {
  String get iconAsset => categoryIcons[iconKey]?.asset ?? AppIcons.ellipsis;

  AppPaletteColor get paletteColor =>
      AppPaletteColor.values.asNameMap()[colorKey] ?? AppPaletteColor.orange;
}

extension CategoryTypeLabel on CategoryType {
  String get label => switch (this) {
    CategoryType.expenses => 'Расходы',
    CategoryType.income => 'Доходы',
  };
}
