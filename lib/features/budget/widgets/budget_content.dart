import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';

typedef BudgetData = ({
  List<Budget> budgets,
  Map<String, Category> categories,
  List<Transaction> transactions,
  DateTime today,
});

/// Keep all three views in sync, including when a period ends overnight.
class BudgetContent extends StatefulWidget {
  const BudgetContent({required this.builder, super.key});
  final Widget Function(BuildContext, BudgetData) builder;

  @override
  State<BudgetContent> createState() => _BudgetContentState();
}

class _BudgetContentState extends State<BudgetContent> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    final now = DateTime.now();
    _timer = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        setState(_schedule);
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final budgets = context.watch<BudgetsCubit>();
    final categories = context.watch<CategoriesCubit>();
    final transactions = context.watch<TransactionsCubit>();
    if (budgets.state.status == BudgetsStatus.failed ||
        categories.state.status == CategoriesStatus.failed ||
        transactions.state.status == TransactionsStatus.failed) {
      return Center(
        child: TextButton(
          onPressed: () {
            budgets.retry();
            categories.retry();
            transactions.retry();
          },
          child: const Text('Повторить загрузку бюджетов'),
        ),
      );
    }
    if (budgets.state.status != BudgetsStatus.ready ||
        categories.state.status != CategoriesStatus.ready ||
        transactions.state.status != TransactionsStatus.ready) {
      return const Center(child: CircularProgressIndicator());
    }
    return widget.builder(context, (
      budgets: budgets.state.budgets,
      categories: {
        for (final item in categories.state.categories) item.id: item,
      },
      transactions: transactions.state.transactions,
      today: DateTime.now(),
    ));
  }
}
