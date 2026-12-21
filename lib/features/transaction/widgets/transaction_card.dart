import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_spacings.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

/// Displays a transaction's category, date and account, and signed amount.
class TransactionCard extends StatelessWidget {
  const TransactionCard({
    required this.title,
    required this.dateAndAccount,
    required this.amount,
    required this.iconAsset,
    super.key,
  });

  final String title;
  final String dateAndAccount;
  final String amount;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppCategoryCard(
      iconAsset: iconAsset,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleSmall),
                Text(dateAndAccount, style: text.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacings.space6),
          Flexible(
            child: Text(
              amount,
              style: text.amountSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
