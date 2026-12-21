import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_trailing_chevron.dart';

/// Displays the account associated with a transaction.
class AccountSelector extends StatelessWidget {
  const AccountSelector({
    required this.name,
    this.balance,
    this.leading,
    required this.onPressed,
    this.showSurface = true,
    super.key,
  });

  final String name;
  final String? balance;
  final AppRowIcon? leading;
  final VoidCallback onPressed;
  final bool showSurface;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = theme.extension<AppStatusColors>();

    const radius = BorderRadius.all(Radius.circular(AppRadiuses.radius14));
    final row = InkWell(
      onTap: onPressed,
      borderRadius: radius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.size52),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacings.space16,
            vertical: AppSpacings.space10,
          ),
          child: Row(
            children: [
              leading ??
                  AppRowIcon(
                    asset: AppIcons.wallet,
                    foregroundColor:
                        status?.info ?? colors.onSecondaryContainer,
                    backgroundColor:
                        status?.infoBackground ?? colors.secondaryContainer,
                  ),
              const SizedBox(width: AppSpacings.space10),
              Expanded(
                flex: 3,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (balance case final balance?) ...[
                const SizedBox(width: AppSpacings.space8),
                Expanded(
                  flex: 2,
                  child: Text(
                    balance,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
              const SizedBox(width: AppSpacings.space6),
              const AppTrailingChevron(),
            ],
          ),
        ),
      ),
    );

    if (!showSurface) return row;

    return Material(color: colors.surface, borderRadius: radius, child: row);
  }
}
