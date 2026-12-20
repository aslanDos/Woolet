import 'package:intl/intl.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/shared/icons/app_icons.dart';

enum AccountType {
  card('Карта', 'Банковская карта', AppIcons.creditCard),
  cash('Наличные', 'Наличные средства', AppIcons.wallet),
  savings('Накопления', 'Накопления', AppIcons.piggyBank);

  const AccountType(this.label, this.description, this.iconAsset);

  final String label;
  final String description;
  final String iconAsset;
}

enum AccountCurrency {
  kzt('KZT', '₸', 1),
  usd('USD', r'$', 500);

  const AccountCurrency(this.code, this.symbol, this.demoRateToTenge);

  final String code;
  final String symbol;

  // Fixed rate used by the prototype to show a total in tenge.
  final int demoRateToTenge;

  String get label => '$symbol $code';

  String formatBalance(int amountMinor) {
    final absolute = amountMinor.abs();
    final fraction = absolute % 100;
    final whole = _amountFormat.format(absolute ~/ 100);
    final sign = amountMinor < 0 ? '−' : '';
    final decimals = fraction == 0
        ? ''
        : ',${fraction.toString().padLeft(2, '0')}';
    return '$sign$whole$decimals\u00a0$symbol';
  }

  static final _amountFormat = NumberFormat.decimalPattern('ru');
}

typedef AccountColor = AppPaletteColor;

class Account {
  const Account({
    required this.name,
    required this.type,
    required this.currency,
    required this.balanceMinor,
    required this.color,
    this.note = '',
  });

  final String name;
  final AccountType type;
  final AccountCurrency currency;
  final int balanceMinor;
  final AccountColor color;
  final String note;

  String get formattedBalance => currency.formatBalance(balanceMinor);

  String get description => currency == AccountCurrency.kzt
      ? type.description
      : '${type.description} · ${currency.code}';

  Map<String, Object> toJson() => {
    'name': name,
    'type': type.name,
    'currency': currency.name,
    'balanceMinor': balanceMinor,
    'color': color.name,
    'note': note,
  };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    name: json['name'] as String,
    type: AccountType.values.byName(json['type'] as String),
    currency: AccountCurrency.values.byName(json['currency'] as String),
    balanceMinor: json['balanceMinor'] as int,
    color: AccountColor.values.byName(json['color'] as String),
    note: json['note'] as String,
  );
}

String totalAccountBalance(Iterable<Account> accounts) {
  var totalMinor = 0;
  for (final account in accounts) {
    totalMinor += account.balanceMinor * account.currency.demoRateToTenge;
  }
  return AccountCurrency.kzt.formatBalance(totalMinor);
}

String activeAccountsLabel(int count) => Intl.plural(
  count,
  locale: 'ru',
  one: '$count активный счёт',
  few: '$count активных счёта',
  other: '$count активных счетов',
);
