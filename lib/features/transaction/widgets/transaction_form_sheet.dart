import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/account/widgets/accounts_sheet.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/transaction/cubit/transactions_cubit.dart';
import 'package:woolet/features/transaction/domain/transaction.dart';
import 'package:woolet/features/transaction/widgets/transaction_accounts.dart';
import 'package:woolet/features/transaction/widgets/transaction_type_selector.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_delete_button.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/date_selector.dart';
import 'package:woolet/shared/widgets/save_button.dart';

const double _transactionSheetHeight = 580;

Future<void> showTransactionFormSheet(
  BuildContext context, {
  Transaction? transaction,
}) => showAppFormSheet<void>(
  context: context,
  builder: (_) => TransactionFormSheet(transaction: transaction),
);

class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({this.transaction, super.key});

  final Transaction? transaction;

  @override
  State<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController.fromValue(
    const TextEditingValue(
      text: '0',
      selection: TextSelection.collapsed(offset: 1),
    ),
  );
  final _note = TextEditingController();
  TransactionType _type = TransactionType.expense;
  bool _transferAccountsSwapped = false;
  int? _primaryAccountId;
  int? _secondaryAccountId;
  String? _categoryId;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  bool _saving = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    final details = widget.transaction?.details;
    if (details == null) return;
    _type = details.type;
    _primaryAccountId = details.accountId;
    _secondaryAccountId = details.destinationAccountId;
    _categoryId = details.categoryId;
    _date = details.date;
    _amount.text = formatAmountInput(details.amountMinor);
    _note.text = details.note;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(
    String? categoryId,
    Account source,
    Account? destination,
  ) async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final amount = parseAmountMinor(_amount.text)!;
    final details = TransactionDetails(
      type: _type,
      amountMinor: amount,
      categoryId: categoryId,
      accountId: source.id,
      destinationAccountId: destination?.id,
      destinationAmountMinor: destination == null
          ? null
          : source.currency.convertMinor(amount, destination.currency),
      currency: source.currency,
      date: _date,
      note: _note.text.trim(),
    );
    final cubit = context.read<TransactionsCubit>();
    final id = widget.transaction?.id;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      if (id == null) {
        await cubit.add(details);
      } else {
        await cubit.update(id, details);
      }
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

  Future<void> _pickAccount({
    required bool primary,
    required int? selectedId,
    required int? excludedId,
  }) async {
    FocusScope.of(context).unfocus();
    final account = await showAccountsSheet(
      context,
      selectedId: selectedId,
      excludedId: excludedId,
    );
    if (!mounted || account == null) return;
    setState(() {
      if (primary) {
        _primaryAccountId = account.id;
        if (excludedId != null) _secondaryAccountId = excludedId;
      } else {
        _primaryAccountId = excludedId;
        _secondaryAccountId = account.id;
      }
    });
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: _date.isAfter(DateTime.now())
          ? _date
          : DateUtils.dateOnly(DateTime.now()),
    );
    if (!mounted || pickedDate == null) return;
    setState(() => _date = pickedDate);
  }

  @override
  Widget build(BuildContext context) {
    final accountState = context.watch<AccountsCubit>().state;
    final accounts = accountState.accounts;
    final isTransfer = _type == TransactionType.transfer;
    final primary =
        accounts
            .where((account) => account.id == _primaryAccountId)
            .firstOrNull ??
        accounts.firstOrNull;
    final alternatives = accounts.where((account) => account.id != primary?.id);
    final secondary =
        alternatives
            .where((account) => account.id == _secondaryAccountId)
            .firstOrNull ??
        alternatives.firstOrNull;
    final (source, destination) = switch ((
      isTransfer,
      _transferAccountsSwapped,
    )) {
      (true, true) => (secondary, primary),
      (true, false) => (primary, secondary),
      (false, _) => (primary, null),
    };

    final cubit = context.watch<CategoriesCubit>();
    final state = cubit.state;
    final categoryType = _type.categoryType;
    final categories = [
      for (final category in state.categories)
        if (category.type == categoryType) category,
    ];
    final selectedId = categories.any((category) => category.id == _categoryId)
        ? _categoryId
        : categories.firstOrNull?.id;
    final categoryReady =
        categoryType == null ||
        (state.status == CategoriesStatus.ready && selectedId != null);
    final canSave =
        accountState.status == AccountsStatus.ready &&
        source != null &&
        (!isTransfer || destination != null) &&
        categoryReady;

    return AppFormSheet(
      title: widget.transaction == null
          ? 'Новая транзакция'
          : 'Редактировать транзакцию',
      headerAction: widget.transaction == null
          ? null
          : AppDeleteButton(
              tooltip: 'Удалить транзакцию',
              message: 'Операция исчезнет из истории. Балансы счетов будут пересчитаны.',
              onDelete: _saving
                  ? null
                  : () => context.read<TransactionsCubit>().delete(
                      widget.transaction!.id,
                    ),
            ),
      preferredHeight: _transactionSheetHeight,
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TransactionTypeSelector(
                value: _type,
                onChanged: (type) {
                  setState(() {
                    _type = type;
                    _categoryId = null;
                  });
                },
              ),
              const SizedBox(height: AppSpacings.space8),
              AmountField(
                controller: _amount,
                currencySymbol:
                    (source?.currency ?? AccountCurrency.kzt).symbol,
                autofocus: widget.transaction == null,
                validator: (input) {
                  final amount = parseAmountMinor(input ?? '') ?? 0;
                  if (amount <= 0) return 'Введите сумму больше нуля';
                  if (source != null &&
                      destination != null &&
                      source.currency.convertMinor(
                            amount,
                            destination.currency,
                          ) ==
                          0) {
                    return 'Сумма зачисления должна быть больше нуля';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacings.space8),
              TransactionAccounts(
                primaryAccount: primary,
                secondaryAccount: secondary,
                isTransfer: isTransfer,
                swapped: _transferAccountsSwapped,
                onPrimaryPressed: () => _pickAccount(
                  primary: true,
                  selectedId: primary?.id,
                  excludedId: isTransfer ? secondary?.id : null,
                ),
                onSecondaryPressed: () => _pickAccount(
                  primary: false,
                  selectedId: secondary?.id,
                  excludedId: primary?.id,
                ),
                onSwap: primary == null || secondary == null
                    ? null
                    : () => setState(() {
                        _transferAccountsSwapped = !_transferAccountsSwapped;
                      }),
              ),
              const SizedBox(height: AppSpacings.space8),
              if (source != null &&
                  destination != null &&
                  source.currency != destination.currency)
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _amount,
                  builder: (context, value, _) {
                    final amount = parseAmountMinor(value.text) ?? 0;
                    final credit = source.currency.convertMinor(
                      amount,
                      destination.currency,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacings.space8,
                      ),
                      child: Text(
                        'К зачислению ${destination.currency.formatBalance(credit)} · 1 \$ = ${AccountCurrency.usd.rateToTenge} ₸',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              if (categoryType != null) ...[
                if (state.status == CategoriesStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else if (state.status == CategoriesStatus.failed)
                  TextButton(
                    onPressed: cubit.retry,
                    child: const Text('Повторить загрузку категорий'),
                  )
                else if (selectedId != null)
                  AppOptionPicker<String>(
                    key: ValueKey(_type),
                    options: [
                      for (final category in categories)
                        AppPickerOption.icon(
                          value: category.id,
                          label: category.name,
                          asset: category.iconAsset,
                        ),
                    ],
                    selected: selectedId,
                    onChanged: (id) => setState(() => _categoryId = id),
                  )
                else
                  const AppEmptyState(
                    message: 'Нет категорий для этого типа операции.',
                  ),
                const SizedBox(height: AppSpacings.space8),
              ],
              DateSelector(date: _date, onPressed: _pickDate),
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_saveFailed)
            Semantics(
              liveRegion: true,
              child: Text(
                'Не удалось сохранить операцию. Попробуйте ещё раз.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          SaveButton(
            onPressed: canSave && !_saving
                ? () => _save(selectedId, source, destination)
                : null,
          ),
        ],
      ),
    );
  }
}
