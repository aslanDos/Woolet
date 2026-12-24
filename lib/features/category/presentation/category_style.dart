import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/shared/icons/app_icons.dart';

const categoryIconGroups = {
  'Еда и напитки': {
    'utensils': (asset: AppIcons.utensils, label: 'Еда'),
    'coffee': (asset: AppIcons.coffee, label: 'Кофе'),
    'pizza': (asset: AppIcons.pizza, label: 'Пицца'),
    'apple': (asset: AppIcons.apple, label: 'Фрукты'),
    'croissant': (asset: AppIcons.croissant, label: 'Выпечка'),
    'sandwich': (asset: AppIcons.sandwich, label: 'Перекус'),
    'ice-cream-cone': (asset: AppIcons.iceCreamCone, label: 'Мороженое'),
    'wine': (asset: AppIcons.wine, label: 'Вино'),
    'cooking-pot': (asset: AppIcons.cookingPot, label: 'Готовка'),
  },
  'Транспорт': {
    'car-front': (asset: AppIcons.carFront, label: 'Транспорт'),
    'bus': (asset: AppIcons.bus, label: 'Автобус'),
    'train-front': (asset: AppIcons.trainFront, label: 'Поезд'),
    'bike': (asset: AppIcons.bike, label: 'Велосипед'),
    'fuel': (asset: AppIcons.fuel, label: 'Бензин'),
    'tram-front': (asset: AppIcons.tramFront, label: 'Трамвай'),
    'circle-parking': (asset: AppIcons.circleParking, label: 'Парковка'),
    'truck': (asset: AppIcons.truck, label: 'Доставка'),
    'wrench': (asset: AppIcons.wrench, label: 'Автосервис'),
  },
  'Дом и быт': {
    'house': (asset: AppIcons.house, label: 'Жильё'),
    'building-2': (asset: AppIcons.building2, label: 'Квартира'),
    'key-round': (asset: AppIcons.keyRound, label: 'Аренда'),
    'sofa': (asset: AppIcons.sofa, label: 'Мебель'),
    'lamp': (asset: AppIcons.lamp, label: 'Освещение'),
    'washing-machine': (asset: AppIcons.washingMachine, label: 'Стирка'),
    'plug': (asset: AppIcons.plug, label: 'Электричество'),
    'droplets': (asset: AppIcons.droplets, label: 'Вода'),
    'hammer': (asset: AppIcons.hammer, label: 'Ремонт'),
  },
  'Покупки': {
    'shopping-bag': (asset: AppIcons.shoppingBag, label: 'Покупки'),
    'shopping-cart': (asset: AppIcons.shoppingCart, label: 'Продукты'),
    'gift': (asset: AppIcons.gift, label: 'Подарок'),
    'shirt': (asset: AppIcons.shirt, label: 'Одежда'),
    'watch': (asset: AppIcons.watch, label: 'Часы'),
    'glasses': (asset: AppIcons.glasses, label: 'Очки'),
    'gem': (asset: AppIcons.gem, label: 'Украшения'),
    'package': (asset: AppIcons.package, label: 'Посылки'),
    'store': (asset: AppIcons.store, label: 'Магазин'),
  },
  'Финансы': {
    'banknote': (asset: AppIcons.banknote, label: 'Деньги'),
    'wallet': (asset: AppIcons.wallet, label: 'Кошелёк'),
    'credit-card': (asset: AppIcons.creditCard, label: 'Карта'),
    'coins': (asset: AppIcons.coins, label: 'Монеты'),
    'piggy-bank': (asset: AppIcons.piggyBank, label: 'Сбережения'),
    'landmark': (asset: AppIcons.landmark, label: 'Банк'),
    'chart-no-axes-combined': (
      asset: AppIcons.chartNoAxesCombined,
      label: 'Инвестиции',
    ),
    'receipt-text': (asset: AppIcons.receiptText, label: 'Счета'),
    'percent': (asset: AppIcons.percent, label: 'Проценты'),
  },
  'Здоровье': {
    'heart': (asset: AppIcons.heart, label: 'Здоровье'),
    'pill': (asset: AppIcons.pill, label: 'Лекарства'),
    'stethoscope': (asset: AppIcons.stethoscope, label: 'Врач'),
    'hospital': (asset: AppIcons.hospital, label: 'Больница'),
    'syringe': (asset: AppIcons.syringe, label: 'Прививки'),
    'ambulance': (asset: AppIcons.ambulance, label: 'Скорая помощь'),
    'heart-pulse': (asset: AppIcons.heartPulse, label: 'Кардиология'),
    'brain': (asset: AppIcons.brain, label: 'Психология'),
    'cross': (asset: AppIcons.cross, label: 'Аптека'),
  },
  'Спорт и отдых': {
    'dumbbell': (asset: AppIcons.dumbbell, label: 'Спорт'),
    'goal': (asset: AppIcons.goal, label: 'Цель'),
    'trophy': (asset: AppIcons.trophy, label: 'Соревнования'),
    'volleyball': (asset: AppIcons.volleyball, label: 'Волейбол'),
    'footprints': (asset: AppIcons.footprints, label: 'Прогулки'),
    'waves': (asset: AppIcons.waves, label: 'Плавание'),
    'tent': (asset: AppIcons.tent, label: 'Кемпинг'),
    'mountain': (asset: AppIcons.mountain, label: 'Горы'),
    'medal': (asset: AppIcons.medal, label: 'Медаль'),
  },
  'Развлечения': {
    'gamepad-2': (asset: AppIcons.gamepad, label: 'Развлечения'),
    'square-play': (asset: AppIcons.squarePlay, label: 'Подписки'),
    'popcorn': (asset: AppIcons.popcorn, label: 'Кино'),
    'music': (asset: AppIcons.music, label: 'Музыка'),
    'ticket': (asset: AppIcons.ticket, label: 'Билеты'),
    'headphones': (asset: AppIcons.headphones, label: 'Наушники'),
    'palette': (asset: AppIcons.palette, label: 'Творчество'),
    'camera': (asset: AppIcons.camera, label: 'Фото'),
    'drama': (asset: AppIcons.drama, label: 'Театр'),
  },
  'Работа и учёба': {
    'briefcase-business': (asset: AppIcons.briefcaseBusiness, label: 'Работа'),
    'graduation-cap': (asset: AppIcons.graduationCap, label: 'Учёба'),
    'book-open': (asset: AppIcons.bookOpen, label: 'Книги'),
    'laptop': (asset: AppIcons.laptop, label: 'Ноутбук'),
    'pencil': (asset: AppIcons.pencil, label: 'Канцелярия'),
    'calculator': (asset: AppIcons.calculator, label: 'Расчёты'),
    'printer': (asset: AppIcons.printer, label: 'Печать'),
    'languages': (asset: AppIcons.languages, label: 'Языки'),
    'folder': (asset: AppIcons.folder, label: 'Документы'),
  },
  'Путешествия': {
    'plane': (asset: AppIcons.plane, label: 'Перелёты'),
    'hotel': (asset: AppIcons.hotel, label: 'Отель'),
    'luggage': (asset: AppIcons.luggage, label: 'Багаж'),
    'map': (asset: AppIcons.map, label: 'Карта местности'),
    'ship': (asset: AppIcons.ship, label: 'Круиз'),
    'umbrella': (asset: AppIcons.umbrella, label: 'Пляж'),
    'compass': (asset: AppIcons.compass, label: 'Экскурсии'),
    'earth': (asset: AppIcons.earth, label: 'Туризм'),
    'tickets-plane': (asset: AppIcons.ticketsPlane, label: 'Авиабилеты'),
  },
  'Семья и питомцы': {
    'baby': (asset: AppIcons.baby, label: 'Дети'),
    'users': (asset: AppIcons.users, label: 'Семья'),
    'blocks': (asset: AppIcons.blocks, label: 'Игрушки'),
    'paw-print': (asset: AppIcons.pawPrint, label: 'Питомцы'),
    'dog': (asset: AppIcons.dog, label: 'Собака'),
    'cat': (asset: AppIcons.cat, label: 'Кошка'),
    'fish': (asset: AppIcons.fish, label: 'Рыбки'),
    'flower-2': (asset: AppIcons.flower2, label: 'Цветы'),
    'cake': (asset: AppIcons.cake, label: 'День рождения'),
  },
  'Прочее': {
    'smartphone': (asset: AppIcons.smartphone, label: 'Телефон'),
    'wifi': (asset: AppIcons.wifi, label: 'Интернет'),
    'scissors': (asset: AppIcons.scissors, label: 'Стрижка'),
    'calendar-days': (asset: AppIcons.calendarDays, label: 'События'),
    'shield-check': (asset: AppIcons.shieldCheck, label: 'Страхование'),
    'leaf': (asset: AppIcons.leaf, label: 'Экология'),
    'star': (asset: AppIcons.star, label: 'Избранное'),
    'flag': (asset: AppIcons.flag, label: 'Планы'),
    'ellipsis': (asset: AppIcons.ellipsis, label: 'Другое'),
  },
};

final categoryIcons = {for (final group in categoryIconGroups.values) ...group};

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
