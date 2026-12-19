import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Labels a section. Supply an action label when a trailing link is needed.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionColor = theme.colorScheme.tertiary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (actionLabel case final label?) ...[
            const SizedBox(width: AppSpacings.space8),
            Flexible(
              child: TextButton(
                onPressed: onActionPressed,
                style: TextButton.styleFrom(
                  foregroundColor: actionColor,
                  disabledForegroundColor: actionColor,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, AppSizes.size32),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(label, textAlign: TextAlign.end)),
                    const SizedBox(width: AppSpacings.space4),
                    SvgPicture.asset(
                      AppIcons.chevronRight,
                      width: AppSizes.size16,
                      height: AppSizes.size16,
                      colorFilter: ColorFilter.mode(
                        actionColor,
                        BlendMode.srcIn,
                      ),
                      excludeFromSemantics: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
