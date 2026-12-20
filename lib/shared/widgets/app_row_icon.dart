import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Gives leading icons in form rows the same size and shape.
class AppRowIcon extends StatelessWidget {
  const AppRowIcon({
    required this.asset,
    this.foregroundColor,
    this.backgroundColor,
    super.key,
  });

  final String asset;
  final Color? foregroundColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: AppSizes.size32,
      height: AppSizes.size32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadiuses.radius10),
      ),
      child: SvgPicture.asset(
        asset,
        width: AppSizes.size18,
        height: AppSizes.size18,
        colorFilter: ColorFilter.mode(
          foregroundColor ?? colors.onSurfaceVariant,
          BlendMode.srcIn,
        ),
        excludeFromSemantics: true,
      ),
    );
  }
}
