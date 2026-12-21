import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Shows the income and expense totals and their change from the prior period.
class HomeCashFlowSummary extends StatelessWidget {
  const HomeCashFlowSummary({required this.transactions, super.key});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    final previous = DateTime(now.year, now.month - 1);

    int total(TransactionType type, DateTime month) {
      var result = 0;
      for (final transaction in transactions) {
        final details = transaction.details;
        if (details.type == type &&
            DateUtils.isSameMonth(details.date, month)) {
          result += details.amountMinor * details.currency.rateToTenge;
        }
      }
      return result;
    }

    String? change(int value, int baseline) {
      if (baseline == 0) return null;
      final percent = ((value - baseline) * 100 / baseline).round();
      return '${percent > 0 ? '+' : ''}$percent%';
    }

    final income = total(TransactionType.income, current);
    final expenses = total(TransactionType.expense, current);
    final colors = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    final incomeCard = _CashFlowCard(
      title: 'Доходы',
      amount: AccountCurrency.kzt.formatBalance(income),
      change: change(income, total(TransactionType.income, previous)),
      icon: AppIcons.arrowDownLeft,
      iconColor: status.success,
      iconBackground: status.successBackground,
    );
    final expensesCard = _CashFlowCard(
      title: 'Расходы',
      amount: AccountCurrency.kzt.formatBalance(expenses),
      change: change(expenses, total(TransactionType.expense, previous)),
      icon: AppIcons.arrowUpRight,
      iconColor: colors.onErrorContainer,
      iconBackground: colors.errorContainer,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelScale = MediaQuery.textScalerOf(context).scale(12) / 12;
          if (constraints.maxWidth < 320 * labelScale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                incomeCard,
                const SizedBox(height: AppSpacings.space12),
                expensesCard,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: incomeCard),
              const SizedBox(width: AppSpacings.space8),
              Expanded(child: expensesCard),
            ],
          );
        },
      ),
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({
    required this.title,
    required this.amount,
    required this.change,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final String amount;
  final String? change;
  final String icon;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiuses.radius18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacings.space16,
          vertical: AppSpacings.space12,
        ),
        child: Row(
          children: [
            Container(
              width: AppSizes.size32,
              height: AppSizes.size32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                icon,
                width: AppSizes.size16,
                height: AppSizes.size16,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: AppSpacings.space8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: text.caption.copyWith(color: colors.onSurface),
                        ),
                      ),
                      if (change case final change?) ...[
                        const SizedBox(width: AppSpacings.space4),
                        DecoratedBox(
                          decoration: ShapeDecoration(
                            color: iconBackground,
                            shape: const StadiumBorder(),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacings.space6,
                              vertical: AppSpacings.space2,
                            ),
                            child: Text(
                              change,
                              style: text.labelSmall!.copyWith(
                                color: iconColor,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacings.space2),
                  Text(amount, style: text.amountSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
