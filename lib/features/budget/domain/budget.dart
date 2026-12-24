import 'package:equatable/equatable.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

class BudgetDetails extends Equatable {
  BudgetDetails({
    required this.name,
    required this.limitMinor,
    required this.start,
    required this.end,
    required Iterable<String> categoryIds,
  }) : categoryIds = List.unmodifiable(categoryIds);

  final String name;
  final int limitMinor;
  final DateTime start;
  final DateTime end;
  final List<String> categoryIds;

  @override
  List<Object> get props => [name, limitMinor, start, end, categoryIds];
}

class Budget extends Equatable {
  const Budget({required this.id, required this.details});
  final int id;
  final BudgetDetails details;

  @override
  List<Object> get props => [id, details];

  bool finished(DateTime today) => details.end.isBefore(_day(today));
  bool active(DateTime today) =>
      !finished(today) && !details.start.isAfter(_day(today));

  int daysLeft(DateTime today) {
    if (finished(today)) return 0;
    final first = today.isBefore(details.start) ? details.start : today;
    // Compare calendar days independently of daylight saving transitions.
    int dayNumber(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return dayNumber(details.end) - dayNumber(first) + 1;
  }

  BudgetUsage usage(Iterable<Transaction> transactions) {
    final ids = details.categoryIds.toSet();
    final expenses = <Transaction>[];
    var spent = 0;
    for (final transaction in transactions) {
      final entry = transaction.details;
      if (entry.type != TransactionType.expense ||
          !ids.contains(entry.categoryId)) {
        continue;
      }
      final date = _day(entry.date);
      if (date.isBefore(details.start) || date.isAfter(details.end)) continue;
      expenses.add(transaction);
      spent += entry.currency.convertMinor(
        entry.amountMinor,
        AccountCurrency.kzt,
      );
    }
    return (expenses: List.unmodifiable(expenses), spentMinor: spent);
  }
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
typedef BudgetUsage = ({List<Transaction> expenses, int spentMinor});
