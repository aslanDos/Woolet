import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Provides a shared surface and category icon for cards.
class AppCategoryCard extends StatelessWidget {
  const AppCategoryCard({
    required this.iconAsset,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : _stacked = false;

  const AppCategoryCard.stacked({
    required this.iconAsset,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : _stacked = true;

  final String iconAsset;
  final Widget child;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool _stacked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = Container(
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
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(
        _stacked ? AppRadiuses.radius24 : AppRadiuses.radius16,
      ),
      side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
    );
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.space16,
        vertical: AppSpacings.space12,
      ),
      child: _stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(height: AppSpacings.space8),
                child,
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: AppSpacings.space12),
                Expanded(child: child),
              ],
            ),
    );

    if (onTap != null || onLongPress != null) {
      return Material(
        color: colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(color: colors.surface, shape: shape),
      child: content,
    );
  }
}
