import 'package:woolet/features/account/models/account.dart';

const demoAccounts = [
  Account(
    name: 'Основной счёт',
    type: AccountType.card,
    currency: AccountCurrency.kzt,
    balanceMinor: 32000000,
    color: AccountColor.blue,
  ),
  Account(
    name: 'Freedom Card',
    type: AccountType.card,
    currency: AccountCurrency.kzt,
    balanceMinor: 2740000,
    color: AccountColor.blue,
  ),
  Account(
    name: 'Наличные',
    type: AccountType.cash,
    currency: AccountCurrency.kzt,
    balanceMinor: 5630000,
    color: AccountColor.peach,
  ),
  Account(
    name: 'Накопительный',
    type: AccountType.savings,
    currency: AccountCurrency.kzt,
    balanceMinor: 10600000,
    color: AccountColor.rose,
  ),
  Account(
    name: 'USD Wallet',
    type: AccountType.cash,
    currency: AccountCurrency.usd,
    balanceMinor: 25000,
    color: AccountColor.green,
  ),
];
