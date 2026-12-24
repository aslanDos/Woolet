import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_spacings.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

/// Displays a transaction's category, date and account, and signed amount.
class TransactionCard extends StatelessWidget {
  const TransactionCard({
    required this.onTap,
    required this.title,
    required this.dateAndAccount,
    required this.amount,
    required this.iconAsset,
    super.key,
  });

  final VoidCallback onTap;
  final String title;
  final String dateAndAccount;
  final String amount;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppCategoryCard.row(
      onTap: onTap,
      iconAsset: iconAsset,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  Text(dateAndAccount, style: text.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacings.space6),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: Text(
                amount,
                style: text.amountSmall,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
