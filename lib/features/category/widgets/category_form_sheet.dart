import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_delete_button.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/save_button.dart';

Future<bool?> showCategoryFormSheet(
  BuildContext context, {
  required CategoryType type,
  Category? category,
}) {
  final categories = context.read<CategoriesCubit>();
  return showAppFormSheet<bool>(
    context: context,
    builder: (_) => CategoryFormSheet(
      type: type,
      category: category,
      onDelete: category == null ? null : () => categories.delete(category.id),
      onSave: (details) => category == null
          ? categories.add(type, details)
          : categories.update(category.id, details),
    ),
  );
}

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({
    required this.type,
    required this.onSave,
    this.category,
    this.onDelete,
    super.key,
  });

  final CategoryType type;
  final Category? category;
  final Future<void> Function()? onDelete;
  final Future<void> Function(CategoryDetails) onSave;

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late String _icon = switch (widget.category?.iconKey) {
    final key? when categoryIcons.containsKey(key) => key,
    null => widget.type == CategoryType.expenses ? 'utensils' : 'banknote',
    _ => 'ellipsis',
  };
  late AppPaletteColor _color =
      widget.category?.paletteColor ?? AppPaletteColor.orange;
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

    final details = (
      name: _name.text.trim(),
      iconKey: _icon,
      colorKey: _color.name,
    );

    try {
      await widget.onSave(details);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }

    if (!mounted) return;
    if (ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _color.palette(context);
    return AppFormSheet(
      title: widget.category == null
          ? 'Новая категория'
          : 'Редактировать категорию',
      headerAction: widget.category == null
          ? null
          : AppDeleteButton(
              tooltip: 'Удалить категорию',
              message: 'Категория «${widget.category!.name}» будет удалена.',
              onDelete: _saving ? null : widget.onDelete,
            ),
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
                  asset: categoryIcons[_icon]!.asset,
                  foregroundColor: palette.ink,
                  backgroundColor: palette.surface,
                ),
              ),
              const SizedBox(height: AppSpacings.space8),
              AppOptionPicker(
                options: [
                  for (final icon in categoryIcons.entries)
                    AppPickerOption.icon(
                      value: icon.key,
                      label: icon.value.label,
                      asset: icon.value.asset,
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
                      color: color.palette(context).ink,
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
            label: widget.category == null ? 'Создать категорию' : 'Сохранить',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
