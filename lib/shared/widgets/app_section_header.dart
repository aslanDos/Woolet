import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Labels a section with an optional count badge and trailing action.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.count,
    this.actionLabel,
    this.onActionPressed,
    super.key,
  });

  final String title;
  final int? count;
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
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (count case final count?) ...[
                    const SizedBox(width: AppSpacings.space8),
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        shape: const StadiumBorder(),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacings.space10,
                          vertical: AppSpacings.space2,
                        ),
                        child: Text(
                          '$count',
                          style: theme.textTheme.labelMedium!.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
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
