import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/budget/widgets/budget_content.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

class BudgetCard extends StatelessWidget {
  const BudgetCard({
    required this.budget,
    required this.data,
    this.usage,
    super.key,
  });

  final Budget budget;
  final BudgetData data;
  final BudgetUsage? usage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final details = budget.details;
    final spent = (usage ?? budget.usage(data.transactions)).spentMinor;
    final fraction = spent / details.limitMinor;
    final over = spent > details.limitMinor;
    final category = data.categories[details.categoryIds.first];
    final palette = category?.paletteColor.palette(context);
    final format = AccountCurrency.kzt.formatBalance;
    final percent = (fraction * 100).round();
    final isPreview = usage == null;
    String period() {
      final date = DateFormat('dd.MM.yy');
      return '${date.format(details.start)} – ${date.format(details.end)}';
    }

    return AppCategoryCard(
      onTap: isPreview ? () => context.push(AppRoutes.budget(budget.id)) : null,
      iconAsset: category?.iconAsset ?? AppIcons.goal,
      iconColor: palette?.ink,
      iconBackgroundColor: palette?.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details.name, style: text.titleSmall),
          if (isPreview)
            Text(
              period(),
              style: text.caption.copyWith(color: colors.onSurfaceVariant),
            ),
          const SizedBox(height: AppSpacings.space8),
          Wrap(
            spacing: AppSpacings.space8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${format(spent)} из ${format(details.limitMinor)}',
                style: text.amountSmall,
              ),
              Text(
                '${NumberFormat.decimalPattern("ru").format(percent)}%',
                style: text.labelMedium?.copyWith(
                  color: over ? colors.error : colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacings.space6),
          LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            color: over ? colors.error : colors.primary,
            minHeight: AppSizes.size8,
            borderRadius: BorderRadius.circular(AppRadiuses.full),
            trackGap: 0,
            stopIndicatorRadius: 0,
          ),
        ],
      ),
    );
  }
}
