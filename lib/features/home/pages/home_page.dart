import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/features/budget/widgets/budget_card.dart';
import 'package:woolet/features/home/widgets/home_balance_card.dart';
import 'package:woolet/features/home/widgets/home_cash_flow_summary.dart';
import 'package:woolet/features/home/widgets/home_greeting_header.dart';
import 'package:woolet/features/transaction/models/transaction_draft.dart';
import 'package:woolet/features/transaction/widgets/transaction_card.dart';
import 'package:woolet/features/transaction/widgets/transaction_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_section_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<TransactionDraft> _transactions = [];

  Future<void> _addTransaction() async {
    final transaction = await showTransactionFormSheet(context);
    if (!mounted || transaction == null) return;
    setState(() => _transactions.insert(0, transaction));
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = StatefulNavigationShell.maybeOf(context);
    final colors = Theme.of(context).colorScheme;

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
                const SizedBox(height: AppSpacings.space8),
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
                const SizedBox(height: AppSpacings.space8),
                const AppSectionHeader(
                  title: 'Последние операции',
                  actionLabel: 'Все операции',
                ),
                for (final transaction in _transactions)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacings.space16,
                      0,
                      AppSpacings.space16,
                      AppSpacings.space12,
                    ),
                    child: TransactionCard(
                      title: transaction.category,
                      dateAndAccount: _transactionSubtitle(transaction),
                      amount: transaction.displayAmount,
                      iconAsset: transaction.iconAsset,
                    ),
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
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacings.space16,
                AppSpacings.space8,
                AppSpacings.space16,
                AppSpacings.space16,
              ),
              child: IconButton.filled(
                onPressed: _addTransaction,
                icon: SvgPicture.asset(
                  AppIcons.plus,
                  width: AppSizes.size24,
                  height: AppSizes.size24,
                  colorFilter: ColorFilter.mode(
                    colors.onPrimary,
                    BlendMode.srcIn,
                  ),
                ),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(AppSizes.size54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadiuses.radius14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _transactionSubtitle(TransactionDraft transaction) {
    final date = transaction.date;
    final label = DateUtils.isSameDay(date, DateTime.now())
        ? 'Сегодня'
        : DateFormat('dd.MM.yyyy').format(date);
    if (transaction.type != TransactionType.transfer) {
      return '$label · Kaspi Gold';
    }
    final accounts = transaction.transferAccounts;
    return accounts == null
        ? label
        : '$label · ${accounts.from} → ${accounts.to}';
  }
}
