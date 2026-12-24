import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

enum CategoryAction { edit, moveUp, moveDown }

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    required this.title,
    required this.iconAsset,
    required this.iconColor,
    required this.iconBackgroundColor,
    required this.onAction,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.enabled,
    super.key,
  });

  final String title;
  final String iconAsset;
  final Color iconColor;
  final Color iconBackgroundColor;
  final ValueChanged<CategoryAction> onAction;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCategoryCard.row(
      iconAsset: iconAsset,
      iconColor: iconColor,
      iconBackgroundColor: iconBackgroundColor,
      child: Row(
        children: [
          Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
          PopupMenuButton<CategoryAction>(
            tooltip: 'Действия для категории «$title»',
            enabled: enabled,
            onSelected: onAction,
            icon: SvgPicture.asset(
              AppIcons.ellipsis,
              width: AppSizes.size20,
              height: AppSizes.size20,
              colorFilter: ColorFilter.mode(
                theme.colorScheme.onSurfaceVariant,
                BlendMode.srcIn,
              ),
              excludeFromSemantics: true,
            ),
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: CategoryAction.edit,
                child: Text('Редактировать'),
              ),
              PopupMenuItem(
                value: CategoryAction.moveUp,
                enabled: canMoveUp,
                child: const Text('Переместить вверх'),
              ),
              PopupMenuItem(
                value: CategoryAction.moveDown,
                enabled: canMoveDown,
                child: const Text('Переместить вниз'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
