import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

/// Shows an account's name, type and balance in its own currency.
class AccountCard extends StatelessWidget {
  const AccountCard({
    required this.account,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final Account account;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = account.paletteColor.palette(context);

    return AppCategoryCard.row(
      onTap: onTap,
      onLongPress: onLongPress,
      iconAsset: account.type.iconAsset,
      iconColor: palette.ink,
      iconBackgroundColor: palette.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(account.name, style: text.titleSmall),
                Text(account.description, style: text.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacings.space8),
          Flexible(
            child: Text(
              account.formattedBalance,
              style: text.amountSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
