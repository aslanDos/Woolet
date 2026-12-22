import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_sizes.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Displays a circular action with an accessible tap target.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    required this.iconAsset,
    required this.tooltip,
    this.onPressed,
    this.showBadge = false,
    this.buttonSize = AppSizes.size40,
    this.iconSize = AppSizes.size20,
    this.iconColor,
    this.backgroundColor,
    super.key,
  });

  AppCircleIconButton.add({
    required ColorScheme colors,
    required String tooltip,
    required VoidCallback onPressed,
    Key? key,
  }) : this(
         key: key,
         iconAsset: AppIcons.plus,
         tooltip: tooltip,
         onPressed: onPressed,
         buttonSize: AppSizes.size36,
         iconSize: AppSizes.size18,
         backgroundColor: colors.primary,
         iconColor: colors.onPrimary,
       );

  final String iconAsset;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool showBadge;
  final double buttonSize;
  final double iconSize;
  final Color? iconColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = SvgPicture.asset(
      iconAsset,
      excludeFromSemantics: true,
      width: iconSize,
      height: iconSize,
      colorFilter: ColorFilter.mode(
        iconColor ?? colors.onSurface,
        BlendMode.srcIn,
      ),
    );

    return IconButton.filled(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor ?? colors.surfaceContainer,
        disabledBackgroundColor: colors.surfaceContainer,
        minimumSize: Size.square(buttonSize),
        fixedSize: Size.square(buttonSize),
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: showBadge
          ? Badge(
              backgroundColor: colors.primary,
              smallSize: AppSizes.size8,
              child: icon,
            )
          : icon,
    );
  }
}
