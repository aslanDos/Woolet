import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/budget/cubit/budgets_cubit.dart';
import 'package:woolet/features/budget/domain/budget.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/category/widgets/category_form_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_delete_button.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_segmented_control.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/date_selector.dart';
import 'package:woolet/shared/widgets/save_button.dart';

Future<bool?> showBudgetFormSheet(
  BuildContext context, {
  Budget? budget,
  VoidCallback? onDeleted,
}) => showAppFormSheet<bool>(
  context: context,
  builder: (_) => BudgetFormSheet(budget: budget, onDeleted: onDeleted),
);

class BudgetFormSheet extends StatefulWidget {
  const BudgetFormSheet({this.budget, this.onDeleted, super.key});
  final Budget? budget;
  final VoidCallback? onDeleted;

  @override
  State<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

enum _Period { month, week, custom }

class _BudgetFormSheetState extends State<BudgetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.budget?.details.name);
  late final _amount = TextEditingController(
    text: formatAmountInput(widget.budget?.details.limitMinor ?? 0),
  );
  late final _ids = <String>{...?widget.budget?.details.categoryIds};
  late DateTime _start;
  late DateTime _end;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = widget.budget?.details.start ?? DateTime(now.year, now.month);
    _end = widget.budget?.details.end ?? DateTime(now.year, now.month + 1, 0);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  DateTime get _lastDate => _end.year > 2200 ? _end : DateTime(2200, 12, 31);
  DateTime get _monthEnd => DateTime(_start.year, _start.month + 1, 0);
  DateTime get _weekEnd => DateTime(_start.year, _start.month, _start.day + 6);
  _Period get _period {
    if (_start.day == 1 && _end == _monthEnd) return _Period.month;
    if (_start.weekday == DateTime.monday && _end == _weekEnd) {
      return _Period.week;
    }
    return _Period.custom;
  }

  Future<void> _preset(_Period period) async {
    FocusScope.of(context).unfocus();
    if (period == _Period.custom) {
      final range = await showDateRangePicker(
        context: context,
        initialDateRange: DateTimeRange(start: _start, end: _end),
        firstDate: DateTime(1900),
        lastDate: _lastDate,
        helpText: 'Период бюджета',
        saveText: 'Выбрать',
        cancelText: 'Отмена',
        confirmText: 'Выбрать',
      );
      if (!mounted || range == null) return;
      setState(() {
        _start = range.start;
        _end = range.end;
      });
      return;
    }
    final now = DateUtils.dateOnly(DateTime.now());
    final anchor = now.isBefore(_start) || now.isAfter(_end) ? _start : now;
    setState(() {
      if (period == _Period.month) {
        _start = DateTime(anchor.year, anchor.month);
        _end = _monthEnd;
      } else {
        _start = DateTime(
          anchor.year,
          anchor.month,
          anchor.day - anchor.weekday + 1,
        );
        _end = _weekEnd;
      }
    });
  }

  Future<void> _pickDate(bool start) async {
    FocusScope.of(context).unfocus();
    final date = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: start ? DateTime(1900) : _start,
      lastDate: _lastDate,
      helpText: start ? 'Начало бюджета' : 'Конец бюджета',
      cancelText: 'Отмена',
      confirmText: 'Выбрать',
    );
    if (date == null || !mounted) return;
    setState(() {
      if (start) {
        _start = date;
        if (_end.isBefore(date)) _end = date;
      } else {
        _end = date;
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final valid = _formKey.currentState!.validate();
    setState(
      () => _error = _ids.isEmpty ? 'Выберите хотя бы одну категорию' : null,
    );
    if (!valid || _error != null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final cubit = context.read<BudgetsCubit>();
    final details = BudgetDetails(
      name: _name.text.trim(),
      limitMinor: parseAmountMinor(_amount.text)!,
      start: _start,
      end: _end,
      categoryIds: _ids,
    );
    try {
      final budget = widget.budget;
      if (budget == null) {
        await cubit.add(details);
      } else {
        await cubit.update(budget.id, details);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Не удалось сохранить бюджет. Попробуйте ещё раз.';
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
    final budget = widget.budget;
    final categories = context.watch<CategoriesCubit>();
    final options = categories.state.categories.where(
      (c) => c.type == CategoryType.expenses,
    );
    final first = options.where((c) => c.id == _ids.firstOrNull).firstOrNull;
    const gap = SizedBox(height: AppSpacings.space8);
    const section = SizedBox(height: AppSpacings.space20);
    return AppFormSheet(
      title: budget == null ? 'Новый бюджет' : 'Изменить бюджет',
      preferredHeight: 680,
      headerAction: budget == null
          ? null
          : AppDeleteButton(
              tooltip: 'Удалить бюджет',
              message:
                  'Бюджет «${budget.details.name}» будет удалён. Операции сохранятся.',
              onDelete: _saving
                  ? null
                  : () async {
                      await context.read<BudgetsCubit>().delete(budget.id);
                      widget.onDeleted?.call();
                    },
            ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: 'Название бюджета',
                leading: AppRowIcon(asset: first?.iconAsset ?? AppIcons.goal),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введите название бюджета'
                    : null,
              ),
              gap,
              AmountField(
                controller: _amount,
                label: 'Лимит',
                currencySymbol: AccountCurrency.kzt.symbol,
                validator: (value) => (parseAmountMinor(value ?? '') ?? 0) > 0
                    ? null
                    : 'Введите лимит больше нуля',
              ),
              section,
              if (categories.state.status == CategoriesStatus.failed)
                TextButton(
                  onPressed: categories.retry,
                  child: const Text('Повторить загрузку категорий'),
                )
              else if (categories.state.status == CategoriesStatus.loading)
                const LinearProgressIndicator()
              else if (options.isEmpty)
                TextButton(
                  onPressed: () => showCategoryFormSheet(
                    context,
                    type: CategoryType.expenses,
                  ),
                  child: const Text('Создать категорию'),
                )
              else
                Wrap(
                  spacing: AppSpacings.space8,
                  runSpacing: AppSpacings.space4,
                  children: [
                    for (final category in options)
                      FilterChip(
                        selected: _ids.contains(category.id),
                        avatar: AppRowIcon(
                          asset: category.iconAsset,
                          foregroundColor: category.paletteColor
                              .palette(context)
                              .ink,
                          backgroundColor: category.paletteColor
                              .palette(context)
                              .surface,
                        ),
                        label: Text(
                          category.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _ids.add(category.id);
                          } else {
                            _ids.remove(category.id);
                          }
                          _error = null;
                        }),
                      ),
                  ],
                ),
              section,
              AppSegmentedControl(
                value: _period,
                options: const {
                  _Period.month: (
                    label: 'Месяц',
                    iconAsset: AppIcons.calendarDays,
                  ),
                  _Period.week: (
                    label: 'Неделя',
                    iconAsset: AppIcons.calendarDays,
                  ),
                  _Period.custom: (label: 'Свой', iconAsset: AppIcons.pencil),
                },
                onChanged: _preset,
              ),
              gap,
              Row(
                spacing: AppSpacings.space6,
                children: [
                  Expanded(
                    child: DateSelector(
                      compact: true,
                      date: _start,
                      onPressed: () => _pickDate(true),
                    ),
                  ),
                  Text(
                    '-',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Expanded(
                    child: DateSelector(
                      compact: true,
                      date: _end,
                      onPressed: () => _pickDate(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          SaveButton(
            label: budget == null ? 'Создать бюджет' : 'Сохранить',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
