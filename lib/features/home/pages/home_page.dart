import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/budget/widgets/budget_card.dart';
import 'package:woolet/features/budget/widgets/budget_content.dart';
import 'package:woolet/features/budget/widgets/budget_form_sheet.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/home/widgets/home_cash_flow_summary.dart';
import 'package:woolet/features/home/widgets/home_greeting_header.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/presentation/transaction_style.dart';
import 'package:woolet/features/transaction/widgets/transaction_card.dart';
import 'package:woolet/features/transaction/widgets/transaction_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_action_button.dart';
import 'package:woolet/shared/widgets/app_balance_card.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';
import 'package:woolet/shared/widgets/app_section_header.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TransactionsCubit>();
    final state = cubit.state;
    final accounts = context.watch<AccountsCubit>().state.accounts;
    final accountsById = {for (final account in accounts) account.id: account};
    final categories = {
      for (final category in context.watch<CategoriesCubit>().state.categories)
        category.id: category,
    };
    final navigationShell = StatefulNavigationShell.maybeOf(context);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const HomeGreetingHeader(
            displayName: 'Aslan',
            hasUnreadNotifications: true,
          ),
          Expanded(
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.only(
                    bottom:
                        AppSpacings.space16 +
                        AppSizes.size54 +
                        AppSpacings.space8,
                  ),
                  children: [
                    const SizedBox(height: AppSpacings.space24),
                    AppBalanceCard(
                      amount: totalAccountBalance(accounts),
                      activeAccountsLabel: activeAccountsLabel(accounts.length),
                      onAccountsPressed: navigationShell == null
                          ? null
                          : () => navigationShell.goBranch(
                              AppSection.accounts.index,
                            ),
                    ),
                    const SizedBox(height: AppSpacings.space8),
                    HomeCashFlowSummary(transactions: state.transactions),
                    const SizedBox(height: AppSpacings.space8),
                    AppSectionHeader(
                      title: 'Бюджеты',
                      actionLabel: 'Все бюджеты',
                      onActionPressed: () => context.push(AppRoutes.budgets),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacings.space16,
                      ),
                      child: BudgetContent(
                        builder: (context, data) {
                          final active = data.budgets
                              .where((item) => item.active(data.today))
                              .firstOrNull;
                          if (active == null) {
                            return TextButton(
                              onPressed: () => showBudgetFormSheet(context),
                              child: const Text('Создать бюджет'),
                            );
                          }
                          return BudgetCard(budget: active, data: data);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacings.space8),
                    const AppSectionHeader(
                      title: 'Последние операции',
                      actionLabel: 'Все операции',
                    ),
                    if (state.status == TransactionsStatus.loading)
                      const Center(child: CircularProgressIndicator())
                    else if (state.status == TransactionsStatus.failed)
                      TextButton(
                        onPressed: cubit.retry,
                        child: const Text('Повторить загрузку операций'),
                      )
                    else if (state.transactions.isEmpty)
                      const AppEmptyState(message: 'У вас пока нет операций.'),
                    for (final (index, transaction)
                        in state.transactions.indexed)
                      Padding(
                        key: ValueKey(transaction.id),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacings.space16,
                        ),
                        child: AppGroupedItem(
                          index: index,
                          count: state.transactions.length,
                          child: TransactionCard(
                            onTap: () => showTransactionFormSheet(
                              context,
                              transaction: transaction,
                            ),
                            title:
                                transaction.details.type ==
                                    TransactionType.transfer
                                ? 'Перевод'
                                : categories[transaction.details.categoryId]
                                          ?.name ??
                                      'Без категории',
                            dateAndAccount: _transactionSubtitle(
                              transaction.details,
                              accountsById,
                            ),
                            amount: transaction.details.displayAmount,
                            iconAsset:
                                transaction.details.type ==
                                    TransactionType.transfer
                                ? AppIcons.arrowLeftRight
                                : categories[transaction.details.categoryId]
                                          ?.iconAsset ??
                                      AppIcons.ellipsis,
                          ),
                        ),
                      ),
                  ],
                ),
                PositionedDirectional(
                  end: AppSpacings.space16,
                  bottom: AppSpacings.space16,
                  child: AppActionButton(
                    onPressed: () => showTransactionFormSheet(context),
                    iconAsset: AppIcons.plus,
                    tooltip: 'Добавить операцию',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _transactionSubtitle(
    TransactionDetails transaction,
    Map<int, Account> accounts,
  ) {
    final date = transaction.date;
    final label = DateUtils.isSameDay(date, DateTime.now())
        ? 'Сегодня'
        : DateFormat('dd.MM.yyyy').format(date);
    final source = accounts[transaction.accountId]?.name;
    if (source == null) return label;
    final destination = accounts[transaction.destinationAccountId]?.name;
    return destination == null
        ? '$label · $source'
        : '$label · $source → $destination';
  }
}
