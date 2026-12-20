import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/features/category/models/category.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';
import 'package:woolet/features/category/widgets/category_card.dart';
import 'package:woolet/features/category/widgets/category_form_sheet.dart';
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

class CategoriesSheet extends StatefulWidget {
  const CategoriesSheet({super.key});

  @override
  State<CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<CategoriesSheet> {
  final _scrollController = ScrollController();
  CategoryType _group = CategoryType.expenses;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    final created = await showCategoryFormSheet(context, type: _group);
    if (mounted && created == true && _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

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

    final defaultCategories = switch (_group) {
      CategoryType.expenses => [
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
      CategoryType.income => [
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

    final savedCategories = context.watch<CategoriesCubit>().state;
    final categories = [
      ...savedCategories.where((category) => category.type == _group).map((
        category,
      ) {
        final palette = category.color.palette(context);
        return card(
          category.name,
          category.iconAsset,
          palette.ink,
          palette.surface,
        );
      }),
      ...defaultCategories,
    ];

    return AppFormSheet(
      title: 'Категории',
      preferredHeight: 720,
      scrollController: _scrollController,
      headerAction: AppCircleIconButton(
        iconAsset: AppIcons.plus,
        tooltip: 'Добавить категорию',
        iconColor: colors.tertiary,
        buttonSize: AppSizes.size48,
        onPressed: _addCategory,
      ),
      bodyHeader: AppSegmentedControl(
        value: _group,
        options: {
          CategoryType.expenses: (
            label: CategoryType.expenses.label,
            iconAsset: AppIcons.arrowUpRight,
          ),
          CategoryType.income: (
            label: CategoryType.income.label,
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
