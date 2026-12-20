import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/category/models/category.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/save_button.dart';

Future<bool?> showCategoryFormSheet(
  BuildContext context, {
  required CategoryType type,
}) {
  final categories = context.read<CategoriesCubit>();
  return showAppFormSheet<bool>(
    context: context,
    builder: (_) => CategoryFormSheet(type: type, onSave: categories.add),
  );
}

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({
    required this.type,
    required this.onSave,
    super.key,
  });

  final CategoryType type;
  final Future<void> Function(Category) onSave;

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  static const _icons = {
    AppIcons.utensils: 'Еда',
    AppIcons.carFront: 'Транспорт',
    AppIcons.house: 'Жильё',
    AppIcons.shoppingBag: 'Покупки',
    AppIcons.dumbbell: 'Спорт',
    AppIcons.heart: 'Здоровье',
    AppIcons.gamepad: 'Развлечения',
    AppIcons.squarePlay: 'Подписки',
    AppIcons.banknote: 'Деньги',
    AppIcons.gift: 'Подарок',
    AppIcons.goal: 'Цель',
    AppIcons.ellipsis: 'Другое',
  };

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  late String _icon = switch (widget.type) {
    CategoryType.expenses => AppIcons.utensils,
    CategoryType.income => AppIcons.banknote,
  };
  AppPaletteColor _color = AppPaletteColor.orange;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });

    final category = Category(
      name: _name.text.trim(),
      type: widget.type,
      iconAsset: _icon,
      color: _color,
    );

    try {
      await widget.onSave(category);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }

    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _color.palette(context);
    return AppFormSheet(
      title: 'Новая категория',
      preferredHeight: 480,
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: 'Название категории',
                validator: (input) => input == null || input.trim().isEmpty
                    ? 'Введите название категории'
                    : null,
                leading: AppRowIcon(
                  asset: _icon,
                  foregroundColor: palette.ink,
                  backgroundColor: palette.surface,
                ),
              ),
              const SizedBox(height: AppSpacings.space8),
              AppOptionPicker(
                options: [
                  for (final icon in _icons.entries)
                    AppPickerOption.icon(
                      value: icon.key,
                      label: icon.value,
                      asset: icon.key,
                    ),
                ],
                selected: _icon,
                onChanged: (icon) => setState(() => _icon = icon),
              ),
              const SizedBox(height: AppSpacings.space8),
              AppOptionPicker(
                options: [
                  for (final color in AppPaletteColor.values)
                    AppPickerOption.color(
                      value: color,
                      label: color.label,
                      palette: color.palette(context),
                    ),
                ],
                selected: _color,
                onChanged: (color) => setState(() => _color = color),
              ),
            ],
          ),
        ),
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_saveFailed)
            Semantics(
              liveRegion: true,
              child: Text(
                'Не удалось сохранить категорию. Попробуйте ещё раз.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          SaveButton(
            label: 'Создать категорию',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
