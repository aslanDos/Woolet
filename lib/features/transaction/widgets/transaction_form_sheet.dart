import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/account/cubit/accounts_cubit.dart';
import 'package:woolet/features/account/domain/account.dart';
import 'package:woolet/features/account/presentation/account_style.dart';
import 'package:woolet/features/account/widgets/accounts_sheet.dart';
import 'package:woolet/features/category/cubit/categories_cubit.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/transaction/models/transaction_draft.dart';
import 'package:woolet/features/transaction/widgets/transaction_accounts.dart';
import 'package:woolet/features/transaction/widgets/transaction_type_selector.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_empty_state.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
import 'package:woolet/shared/widgets/date_selector.dart';
import 'package:woolet/shared/widgets/save_button.dart';

const double _transactionSheetHeight = 580;

Future<TransactionDraft?> showTransactionFormSheet(BuildContext context) =>
    showAppFormSheet<TransactionDraft>(
      context: context,
      builder: (_) => const TransactionFormSheet(),
    );

/// Collects a new transaction and returns it when the form is saved.
class TransactionFormSheet extends StatefulWidget {
  const TransactionFormSheet({super.key});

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

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save(String? categoryId, Account source, Account? destination) {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      TransactionDraft(
        type: _type,
        amountMinor: parseAmountMinor(_amount.text)!,
        categoryId: categoryId,
        accountId: source.id,
        destinationAccountId: destination?.id,
        currency: source.currency,
        date: _date,
        note: _note.text.trim(),
      ),
    );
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
      } else {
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
      lastDate: DateUtils.dateOnly(DateTime.now()),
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
    final categoryType = switch (_type) {
      TransactionType.expense => CategoryType.expenses,
      TransactionType.income => CategoryType.income,
      TransactionType.transfer => null,
    };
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
      title: 'Новая транзакция',
      preferredHeight: _transactionSheetHeight,
      body: Form(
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
              currencySymbol: (source?.currency ?? AccountCurrency.kzt).symbol,
              autofocus: true,
              validator: (input) => (parseAmountMinor(input ?? '') ?? 0) > 0
                  ? null
                  : 'Введите сумму больше нуля',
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
      footer: SaveButton(
        onPressed: canSave
            ? () => _save(selectedId, source, destination)
            : null,
      ),
    );
  }
}
