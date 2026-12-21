import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

/// Shows how much of a category budget has been used.
class BudgetCard extends StatelessWidget {
  const BudgetCard({
    required this.title,
    required this.iconAsset,
    required this.spent,
    required this.limit,
    super.key,
  });

  static final _amountFormat = NumberFormat.decimalPattern('ru');

  final String title;
  final String iconAsset;
  final int spent;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final fraction = limit > 0 ? spent / limit : 0.0;

    return AppCategoryCard(
      iconAsset: iconAsset,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(title, style: text.titleSmall),
                          Text(
                            '${_amountFormat.format(spent)} ₸ из ${_amountFormat.format(limit)} ₸',
                            style: text.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacings.space8),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppRadiuses.radius11,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacings.space8,
                          vertical: AppSpacings.space4,
                        ),
                        child: Text(
                          '${(fraction * 100).round()}%',
                          style: text.labelSmall!.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacings.space6),
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: AppSizes.size8,
                    borderRadius: BorderRadius.circular(AppRadiuses.full),
                    trackGap: 0,
                    stopIndicatorRadius: 0,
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
