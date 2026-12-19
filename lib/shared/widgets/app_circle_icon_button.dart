import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_sizes.dart';

/// Use for circular, icon-only actions in a screen header.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    required this.iconAsset,
    required this.tooltip,
    this.onPressed,
    this.showBadge = false,
    super.key,
  });

  final String iconAsset;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = SvgPicture.asset(
      iconAsset,
      width: AppSizes.size20,
      height: AppSizes.size20,
      colorFilter: ColorFilter.mode(colors.onSurface, BlendMode.srcIn),
    );

    return IconButton.filled(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: colors.surfaceContainer,
        disabledBackgroundColor: colors.surfaceContainer,
        fixedSize: const Size.square(AppSizes.size40),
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
