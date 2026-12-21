import 'package:equatable/equatable.dart';

enum AccountType { card, cash, savings }

enum AccountCurrency {
  kzt(1),
  usd(500);

  const AccountCurrency(this.rateToTenge);
  final int rateToTenge;

  int convertMinor(int amount, AccountCurrency target) {
    final rate = target.rateToTenge;
    return (amount * rateToTenge + rate ~/ 2) ~/ rate;
  }
}

typedef AccountDetails = ({
  String name,
  AccountType type,
  AccountCurrency currency,
  int balanceMinor,
  String colorKey,
  String note,
});

class Account extends Equatable {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.balanceMinor,
    required this.colorKey,
    required this.note,
  });

  final int id;
  final String name;
  final AccountType type;
  final AccountCurrency currency;
  final int balanceMinor;
  final String colorKey;
  final String note;

  @override
  List<Object> get props => [
    id,
    name,
    type,
    currency,
    balanceMinor,
    colorKey,
    note,
  ];
}
