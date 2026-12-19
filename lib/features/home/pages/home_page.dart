import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/features/budget/widgets/budget_card.dart';
import 'package:woolet/features/home/widgets/home_balance_card.dart';
import 'package:woolet/features/home/widgets/home_cash_flow_summary.dart';
import 'package:woolet/features/home/widgets/home_greeting_header.dart';
import 'package:woolet/features/transaction/widgets/transaction_card.dart';
import 'package:woolet/shared/constants/app_spacings.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_section_header.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationShell = StatefulNavigationShell.maybeOf(context);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const SizedBox(height: AppSpacings.space8),
          const HomeGreetingHeader(
            displayName: 'Aslan',
            hasUnreadNotifications: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacings.space24),
              children: [
                const SizedBox(height: AppSpacings.space24),
                HomeBalanceCard(
                  amount: '₸ 482 300',
                  activeAccountsLabel: '3 активных счёта',
                  onAccountsPressed: navigationShell == null
                      ? null
                      : () =>
                            navigationShell.goBranch(AppSection.accounts.index),
                ),
                const SizedBox(height: AppSpacings.space8),
                const HomeCashFlowSummary(
                  income: '450 000 ₸',
                  incomeChange: '+8%',
                  expenses: '167 700 ₸',
                  expensesChange: '−12%',
                ),
                const SizedBox(height: AppSpacings.space24),
                const AppSectionHeader(
                  title: 'Бюджеты',
                  actionLabel: 'Все бюджеты',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacings.space16,
                  ),
                  child: BudgetCard(
                    title: 'Продукты',
                    iconAsset: AppIcons.shoppingCart,
                    spent: 62500,
                    limit: 100000,
                  ),
                ),
                const SizedBox(height: AppSpacings.space24),
                const AppSectionHeader(
                  title: 'Последние операции',
                  actionLabel: 'Все операции',
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacings.space16,
                  ),
                  child: TransactionCard(
                    title: 'Продукты',
                    dateAndAccount: 'Сегодня · Kaspi Gold',
                    amount: '− 18 200 ₸',
                    iconAsset: AppIcons.shoppingCart,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
