import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/widgets/category_card.dart';
import 'package:woolet/features/category/widgets/category_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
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
  bool _moving = false;
  bool _moveFailed = false;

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

  Future<void> _handleAction(Category category, CategoryAction action) async {
    if (action == CategoryAction.edit) {
      await showCategoryFormSheet(
        context,
        type: category.type,
        category: category,
      );
      return;
    }
    if (_moving) return;
    setState(() {
      _moving = true;
      _moveFailed = false;
    });
    try {
      await context.read<CategoriesCubit>().move(
        category.id,
        action == CategoryAction.moveUp ? CategoryMove.up : CategoryMove.down,
      );
    } catch (_) {
      if (mounted) setState(() => _moveFailed = true);
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.watch<CategoriesCubit>();
    final state = cubit.state;
    final categories = state.categories
        .where((item) => item.type == _group)
        .toList();
    final ready = state.status == CategoriesStatus.ready;

    return AppFormSheet(
      title: 'Категории',
      preferredHeight: 720,
      scrollController: _scrollController,
      headerAction: ready
          ? AppCircleIconButton(
              iconAsset: AppIcons.plus,
              tooltip: 'Добавить категорию',
              iconColor: theme.colorScheme.tertiary,
              buttonSize: AppSizes.size48,
              onPressed: _addCategory,
            )
          : null,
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
        onChanged: (group) => setState(() {
          _group = group;
          _moveFailed = false;
        }),
      ),
      body: switch (state.status) {
        CategoriesStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        CategoriesStatus.failed => Column(
          children: [
            const Text('Не удалось загрузить категории.'),
            TextButton(onPressed: cubit.retry, child: const Text('Повторить')),
          ],
        ),
        CategoriesStatus.ready when categories.isEmpty => AppEmptyState(
          message: _group == CategoryType.expenses
              ? 'Пока нет категорий расходов.'
              : 'Пока нет категорий доходов.',
        ),
        CategoriesStatus.ready => Column(
          children: [
            if (_moveFailed)
              Semantics(
                liveRegion: true,
                child: Text(
                  'Не удалось изменить порядок категорий.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            for (final (index, category) in categories.indexed)
              Padding(
                key: ValueKey(category.id),
                padding: EdgeInsets.only(
                  top: index == 0 ? 0 : AppSpacings.space12,
                ),
                child: _buildCard(category, index, categories.length),
              ),
          ],
        ),
      },
    );
  }

  Widget _buildCard(Category category, int index, int length) {
    final palette = category.paletteColor.palette(context);
    return CategoryCard(
      title: category.name,
      iconAsset: category.iconAsset,
      iconColor: palette.ink,
      iconBackgroundColor: palette.surface,
      enabled: !_moving,
      canMoveUp: index > 0,
      canMoveDown: index + 1 < length,
      onAction: (action) => _handleAction(category, action),
    );
  }
}
