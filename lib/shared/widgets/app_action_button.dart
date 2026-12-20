import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// A square icon button for a prominent screen action.
class AppActionButton extends StatelessWidget {
  const AppActionButton({
    required this.iconAsset,
    required this.tooltip,
    required this.onPressed,
    this.tonal = false,
    super.key,
  });

  final String iconAsset;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return IconButton.filled(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Builder(
        builder: (context) => SvgPicture.asset(
          iconAsset,
          width: AppSizes.size24,
          height: AppSizes.size24,
          colorFilter: ColorFilter.mode(
            IconTheme.of(context).color!,
            BlendMode.srcIn,
          ),
          excludeFromSemantics: true,
        ),
      ),
      style: IconButton.styleFrom(
        backgroundColor: tonal ? colors.secondaryContainer : colors.primary,
        foregroundColor: tonal ? colors.tertiary : colors.onPrimary,
        disabledBackgroundColor: tonal
            ? colors.secondaryContainer.withValues(alpha: 0.55)
            : null,
        disabledForegroundColor: tonal
            ? colors.tertiary.withValues(alpha: 0.55)
            : null,
        fixedSize: Size.square(tonal ? AppSizes.size48 : AppSizes.size54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiuses.radius14),
        ),
      ),
    );
  }
}
