import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Gives leading icons in form rows the same size and shape.
class AppRowIcon extends StatelessWidget {
  const AppRowIcon({
    required String this.asset,
    this.foregroundColor,
    this.backgroundColor,
    super.key,
  }) : symbol = null;

  const AppRowIcon.symbol({
    required String this.symbol,
    this.foregroundColor,
    this.backgroundColor,
    super.key,
  }) : asset = null;

  final String? asset;
  final String? symbol;
  final Color? foregroundColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = foregroundColor ?? colors.onSurfaceVariant;

    return Container(
      width: AppSizes.size32,
      height: AppSizes.size32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadiuses.radius10),
      ),
      child: switch (asset) {
        final asset? => SvgPicture.asset(
          asset,
          width: AppSizes.size18,
          height: AppSizes.size18,
          colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
          excludeFromSemantics: true,
        ),
        null => ExcludeSemantics(
          child: Text(
            symbol!,
            style: theme.textTheme.titleMedium?.copyWith(color: foreground),
          ),
        ),
      },
    );
  }
}
