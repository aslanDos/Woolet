import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/features/category/widgets/category_card.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_segmented_control.dart';

Future<void> showCategoriesSheet(BuildContext context) =>
    showAppFormSheet<void>(
      context: context,
      builder: (_) => const CategoriesSheet(),
    );

enum _CategoryGroup { expenses, income }

class CategoriesSheet extends StatefulWidget {
  const CategoriesSheet({super.key});

  @override
  State<CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<CategoriesSheet> {
  _CategoryGroup _group = _CategoryGroup.expenses;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);

    CategoryCard card(
      String title,
      String iconAsset,
      Color ink,
      Color background,
    ) => CategoryCard(
      title: title,
      iconAsset: iconAsset,
      iconColor: ink,
      iconBackgroundColor: background,
    );

    final categories = switch (_group) {
      _CategoryGroup.expenses => [
        card(
          'Еда',
          AppIcons.utensils,
          colors.tertiary,
          colors.secondaryContainer,
        ),
        card(
          'Транспорт',
          AppIcons.carFront,
          status.info,
          status.infoBackground,
        ),
        card(
          'Жильё',
          AppIcons.house,
          colors.onTertiaryContainer,
          colors.tertiaryContainer,
        ),
        card(
          'Покупки',
          AppIcons.shoppingBag,
          colors.onErrorContainer,
          colors.errorContainer,
        ),
        card(
          'Спорт',
          AppIcons.dumbbell,
          status.warning,
          status.warningBackground,
        ),
        card(
          'Здоровье',
          AppIcons.heart,
          status.success,
          status.successBackground,
        ),
        card(
          'Развлечения',
          AppIcons.gamepad,
          colors.onTertiaryContainer,
          colors.tertiaryContainer,
        ),
        card(
          'Подписки',
          AppIcons.squarePlay,
          status.info,
          status.infoBackground,
        ),
      ],
      _CategoryGroup.income => [
        card(
          'Зарплата',
          AppIcons.banknote,
          status.success,
          status.successBackground,
        ),
        card(
          'Подарки',
          AppIcons.gift,
          colors.tertiary,
          colors.secondaryContainer,
        ),
        card(
          'Другое',
          AppIcons.ellipsis,
          colors.onSurfaceVariant,
          colors.surfaceContainer,
        ),
      ],
    };

    return AppFormSheet(
      title: 'Категории',
      preferredHeight: 720,
      headerAction: AppCircleIconButton(
        iconAsset: AppIcons.plus,
        tooltip: 'Добавить категорию',
        iconColor: colors.tertiary,
        buttonSize: AppSizes.size48,
      ),
      bodyHeader: AppSegmentedControl(
        value: _group,
        options: const {
          _CategoryGroup.expenses: (
            label: 'Расходы',
            iconAsset: AppIcons.arrowUpRight,
          ),
          _CategoryGroup.income: (
            label: 'Доходы',
            iconAsset: AppIcons.arrowDownLeft,
          ),
        },
        onChanged: (group) => setState(() => _group = group),
      ),
      body: Column(
        children: [
          for (final (index, category) in categories.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacings.space12),
            category,
          ],
        ],
      ),
    );
  }
}
