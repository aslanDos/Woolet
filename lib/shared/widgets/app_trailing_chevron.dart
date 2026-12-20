import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_sizes.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Indicates that the row leads to a selection or another screen.
class AppTrailingChevron extends StatelessWidget {
  const AppTrailingChevron({super.key});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    AppIcons.chevronRight,
    width: AppSizes.size16,
    height: AppSizes.size16,
    colorFilter: ColorFilter.mode(
      Theme.of(context).colorScheme.onSurfaceVariant,
      BlendMode.srcIn,
    ),
    matchTextDirection: true,
    excludeFromSemantics: true,
  );
}
