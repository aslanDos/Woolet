import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Shows the income and expense totals and their change from the prior period.
class HomeCashFlowSummary extends StatelessWidget {
  const HomeCashFlowSummary({
    required this.income,
    required this.incomeChange,
    required this.expenses,
    required this.expensesChange,
    super.key,
  });

  final String income;
  final String incomeChange;
  final String expenses;
  final String expensesChange;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    final incomeCard = _CashFlowCard(
      title: 'Доходы',
      amount: income,
      change: incomeChange,
      icon: AppIcons.arrowDownLeft,
      iconColor: status.success,
      iconBackground: status.successBackground,
    );
    final expensesCard = _CashFlowCard(
      title: 'Расходы',
      amount: expenses,
      change: expensesChange,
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
  final String change;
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
