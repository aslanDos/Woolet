import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.title,
    required this.iconAsset,
    required this.iconColor,
    required this.iconBackgroundColor,
    super.key,
  });

  final String title;
  final String iconAsset;
  final Color iconColor;
  final Color iconBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCategoryCard(
      iconAsset: iconAsset,
      iconColor: iconColor,
      iconBackgroundColor: iconBackgroundColor,
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
          const SizedBox(width: AppSpacings.space8),
          SvgPicture.asset(
            AppIcons.ellipsis,
            width: AppSizes.size20,
            height: AppSizes.size20,
            colorFilter: ColorFilter.mode(
              theme.colorScheme.onSurfaceVariant,
              BlendMode.srcIn,
            ),
            excludeFromSemantics: true,
          ),
        ],
      ),
    );
  }
}
