import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Provides the shared surface and category icon for financial summary cards.
class AppCategoryCard extends StatelessWidget {
  const AppCategoryCard({
    required this.iconAsset,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    super.key,
  });

  final String iconAsset;
  final Widget child;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiuses.radius16),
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
              width: AppSizes.size40,
              height: AppSizes.size40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBackgroundColor ?? colors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadiuses.radius12),
              ),
              child: SvgPicture.asset(
                iconAsset,
                width: AppSizes.size24,
                height: AppSizes.size24,
                colorFilter: ColorFilter.mode(
                  iconColor ?? colors.tertiary,
                  BlendMode.srcIn,
                ),
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: AppSpacings.space12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
