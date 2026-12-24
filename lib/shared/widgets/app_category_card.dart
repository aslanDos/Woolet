import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

enum _Layout { card, row, stacked }

/// Shares icon and content spacing across standalone cards and grouped rows.
class AppCategoryCard extends StatelessWidget {
  const AppCategoryCard({
    required String this.iconAsset,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : symbol = null,
       _layout = _Layout.card;

  const AppCategoryCard.row({
    this.iconAsset,
    this.symbol,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : assert((iconAsset == null) != (symbol == null)),
       _layout = _Layout.row;

  const AppCategoryCard.stacked({
    required String this.iconAsset,
    required this.child,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onLongPress,
    super.key,
  }) : symbol = null,
       _layout = _Layout.stacked;

  final String? iconAsset;
  final String? symbol;
  final Widget child;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final _Layout _layout;

  static const labelIndent =
      AppSpacings.space16 + AppSizes.size40 + AppSpacings.space12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = iconColor ?? colors.tertiary;
    final icon = Container(
      width: AppSizes.size40,
      height: AppSizes.size40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: iconBackgroundColor ?? colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadiuses.radius12),
      ),
      child: switch (symbol) {
        final sign? => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            sign,
            style: theme.textTheme.titleMedium?.copyWith(color: foreground),
          ),
        ),
        null => SvgPicture.asset(
          iconAsset!,
          width: AppSizes.size24,
          height: AppSizes.size24,
          colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
          excludeFromSemantics: true,
        ),
      },
    );

    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.space16,
        vertical: AppSpacings.space12,
      ),
      child: _layout == _Layout.stacked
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

    final interactive = onTap != null || onLongPress != null;
    final row = interactive
        ? InkWell(onTap: onTap, onLongPress: onLongPress, child: content)
        : content;
    if (_layout == _Layout.row) return row;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(
        _layout == _Layout.stacked
            ? AppRadiuses.radius24
            : AppRadiuses.radius16,
      ),
      side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
    );
    if (interactive) {
      return Material(
        color: colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: row,
      );
    }
    return DecoratedBox(
      decoration: ShapeDecoration(color: colors.surface, shape: shape),
      child: content,
    );
  }
}
