import 'package:flutter/material.dart';
import 'package:woolet/features/currency/domain/currency.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    required this.currency,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final Currency currency;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      selected: onTap == null ? null : selected,
      inMutuallyExclusiveGroup: onTap != null,
      child: AppCategoryCard.row(
        symbol: currency.symbol,
        iconColor: selected ? colors.tertiary : colors.onSurfaceVariant,
        iconBackgroundColor: selected ? colors.secondaryContainer : null,
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(currency.name, style: theme.textTheme.titleSmall),
            ),
            const SizedBox(width: AppSpacings.space12),
            Text(currency.code, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
