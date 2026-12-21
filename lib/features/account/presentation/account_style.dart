import 'package:intl/intl.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/shared/icons/app_icons.dart';

extension AccountTypeStyle on AccountType {
  String get label => switch (this) {
    AccountType.card => 'Карта',
    AccountType.cash => 'Наличные',
    AccountType.savings => 'Накопления',
  };

  String get description => switch (this) {
    AccountType.card => 'Банковская карта',
    AccountType.cash => 'Наличные средства',
    AccountType.savings => 'Накопления',
  };

  String get iconAsset => switch (this) {
    AccountType.card => AppIcons.creditCard,
    AccountType.cash => AppIcons.wallet,
    AccountType.savings => AppIcons.piggyBank,
  };
}

extension AccountCurrencyStyle on AccountCurrency {
  String get code => switch (this) {
    AccountCurrency.kzt => 'KZT',
    AccountCurrency.usd => 'USD',
  };

  String get symbol => switch (this) {
    AccountCurrency.kzt => '₸',
    AccountCurrency.usd => r'$',
  };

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
}

final _amountFormat = NumberFormat.decimalPattern('ru');

extension AccountStyle on Account {
  AppPaletteColor get paletteColor =>
      AppPaletteColor.values.asNameMap()[colorKey] ?? AppPaletteColor.orange;

  String get formattedBalance => currency.formatBalance(balanceMinor);

  String get description => currency == AccountCurrency.kzt
      ? type.description
      : '${type.description} · ${currency.code}';
}

String totalAccountBalance(Iterable<Account> accounts) {
  var totalMinor = 0;
  for (final account in accounts) {
    // Preserve the balance summary's existing fixed conversion.
    final rate = account.currency == AccountCurrency.kzt ? 1 : 500;
    totalMinor += account.balanceMinor * rate;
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
