import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/widgets/budget_card.dart';
import 'package:woolet/features/budget/widgets/budget_content.dart';
import 'package:woolet/features/budget/widgets/budget_form_sheet.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/transaction/presentation/transaction_style.dart';
import 'package:woolet/features/transaction/widgets/transaction_card.dart';
import 'package:woolet/features/transaction/widgets/transaction_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_app_bar.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';

class BudgetDetailPage extends StatelessWidget {
  const BudgetDetailPage({required this.id, super.key});
  final int id;

  @override
  Widget build(BuildContext context) {
    final budget = context.select(
      (BudgetsCubit cubit) =>
          cubit.state.budgets.where((item) => item.id == id).firstOrNull,
    );
    final date = DateFormat('dd.MM.yyyy');
    return Scaffold(
      appBar: AppAppBar(
        title: 'Бюджет',
        subtitle: budget == null
            ? null
            : '${date.format(budget.details.start)} – ${date.format(budget.details.end)}',
        action: budget == null
            ? null
            : AppCircleIconButton(
                iconAsset: AppIcons.pencil,
                tooltip: 'Редактировать бюджет',
                onPressed: () async {
                  var deleted = false;
                  await showBudgetFormSheet(
                    context,
                    budget: budget,
                    onDeleted: () => deleted = true,
                  );
                  if (deleted &&
                      context.mounted &&
                      ModalRoute.of(context)?.isCurrent == true) {
                    Navigator.of(context).maybePop();
                  }
                },
              ),
      ),
      body: BudgetContent(
        builder: (context, data) {
          if (budget == null) {
            return const AppEmptyState(
              message: 'Бюджет не найден',
              showMascot: false,
            );
          }
          final usage = budget.usage(data.transactions);
          final expenses = usage.expenses;
          final left = budget.details.limitMinor - usage.spentMinor;
          final theme = Theme.of(context);
          return SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacings.space16,
                AppSpacings.space8,
                AppSpacings.space16,
                AppSpacings.space24,
              ),
              itemCount: 1 + expenses.length,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BudgetCard(budget: budget, data: data, usage: usage),
                      const SizedBox(height: AppSpacings.space12),
                      AppGroupedSection(
                        children: [
                          _Metric(
                            asset: AppIcons.wallet,
                            label: left < 0 ? 'Перерасход' : 'Осталось',
                            value: AccountCurrency.kzt.formatBalance(
                              left.abs(),
                            ),
                            warning: left < 0,
                          ),
                          _Metric(
                            asset: AppIcons.calendarDays,
                            label: budget.details.start.isAfter(data.today)
                                ? 'Дней в периоде'
                                : 'Дней осталось',
                            value: '${budget.daysLeft(data.today)}',
                          ),
                          _Metric(
                            asset: AppIcons.chartNoAxesCombined,
                            label: 'Расходных операций',
                            value: '${expenses.length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacings.space24),
                      Text(
                        'Расходы по бюджету',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacings.space8),
                      Text(
                        budget.details.categoryIds
                            .map((id) => data.categories[id]?.name)
                            .nonNulls
                            .join(' · '),
                        style: theme.textTheme.caption.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacings.space12),
                      if (expenses.isEmpty)
                        const AppEmptyState(
                          message: 'За этот период расходов нет',
                          showMascot: false,
                        ),
                    ],
                  );
                }
                final transaction = expenses[index - 1];
                final entry = transaction.details;
                final category = data.categories[entry.categoryId];
                return AppGroupedItem(
                  index: index - 1,
                  count: expenses.length,
                  child: TransactionCard(
                    onTap: () => showTransactionFormSheet(
                      context,
                      transaction: transaction,
                    ),
                    title: category?.name ?? 'Без категории',
                    dateAndAccount: date.format(entry.date),
                    amount: entry.displayAmount,
                    iconAsset: category?.iconAsset ?? AppIcons.ellipsis,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.asset,
    required this.label,
    required this.value,
    this.warning = false,
  });
  final String asset, label, value;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.space16,
        vertical: AppSpacings.space10,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            AppRowIcon(asset: asset),
            const SizedBox(width: AppSpacings.space10),
            Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
            const SizedBox(width: AppSpacings.space8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.55,
              ),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.amountSmall.copyWith(
                  color: warning
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
