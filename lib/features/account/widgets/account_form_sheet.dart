import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/currency/widgets/currencies_sheet.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_delete_button.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_segmented_control.dart';
import 'package:woolet/shared/widgets/app_selection_row.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/save_button.dart';

Future<void> showAccountFormSheet(BuildContext context, {Account? account}) {
  final accounts = context.read<AccountsCubit>();
  return showAppFormSheet<void>(
    context: context,
    builder: (_) => AccountFormSheet(
      account: account,
      onDelete: account == null ? null : () => accounts.delete(account.id),
      onSave: account == null
          ? accounts.add
          : (details) => accounts.update(account.id, details),
    ),
  );
}

class AccountFormSheet extends StatefulWidget {
  const AccountFormSheet({
    required this.onSave,
    this.account,
    this.onDelete,
    super.key,
  });

  final Account? account;
  final Future<void> Function()? onDelete;
  final Future<void> Function(AccountDetails) onSave;

  @override
  State<AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<AccountFormSheet> {
  late AccountCurrency _currency =
      widget.account?.currency ?? AccountCurrency.kzt;

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _balance = TextEditingController(text: '0');
  final _note = TextEditingController();

  AccountType _type = AccountType.card;
  AppPaletteColor _color = AppPaletteColor.orange;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    if (account == null) return;
    _name.text = account.name;
    _balance.text = formatAmountInput(account.balanceMinor);
    _note.text = account.note;
    _type = account.type;
    _color = account.paletteColor;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickCurrency() async {
    FocusScope.of(context).unfocus();
    final supported = {
      for (final value in AccountCurrency.values) value.code: value,
    };
    final selected = await showCurrenciesSheet(
      context,
      selectedCode: _currency.code,
      allowedCodes: supported.keys.toSet(),
    );
    if (!mounted || selected == null) return;
    setState(() => _currency = supported[selected.code]!);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final AccountDetails details = (
      name: _name.text.trim(),
      type: _type,
      currency: _currency,
      balanceMinor: parseAmountMinor(_balance.text)!,
      colorKey: _color.name,
      note: _note.text.trim(),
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
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppFormSheet(
      title: widget.account == null ? 'Новый счёт' : 'Редактировать счёт',
      headerAction: widget.account == null
          ? null
          : AppDeleteButton(
              tooltip: 'Удалить счёт',
              message:
                  'Счёт «${widget.account!.name}» и его баланс будут удалены.',
              onDelete: _saving ? null : widget.onDelete,
            ),
      preferredHeight: 580,
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSegmentedControl(
                value: _type,
                options: {
                  for (final type in AccountType.values)
                    type: (label: type.label, iconAsset: type.iconAsset),
                },
                onChanged: (type) => setState(() => _type = type),
              ),
              const SizedBox(height: AppSpacings.space8),
              AppTextField(
                controller: _name,
                label: 'Название счёта',
                textInputAction: TextInputAction.next,
                validator: (input) => input == null || input.trim().isEmpty
                    ? 'Введите название счёта'
                    : null,
              ),
              const SizedBox(height: AppSpacings.space8),
              AmountField(
                controller: _balance,
                currencySymbol: _currency.symbol,
                label: widget.account == null ? 'Начальный баланс' : 'Баланс',
                signed: true,
                validator: (input) => parseAmountMinor(input ?? '') == null
                    ? 'До 12 цифр и двух знаков после запятой'
                    : null,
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
              const SizedBox(height: AppSpacings.space8),
              AppSelectionRow(
                leading: AppRowIcon.symbol(symbol: _currency.symbol),
                label: _currency.code,
                onPressed: widget.account == null && !_saving
                    ? _pickCurrency
                    : null,
              ),
              const SizedBox(height: AppSpacings.space8),
              AppTextField(
                controller: _note,
                label: 'Заметка (необязательно)',
                leading: const AppRowIcon(asset: AppIcons.stickyNote),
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
                'Не удалось сохранить счёт. Попробуйте ещё раз.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          SaveButton(
            label: widget.account == null ? 'Создать счёт' : 'Сохранить',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
