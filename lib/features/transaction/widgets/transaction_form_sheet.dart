import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/presentation/category_style.dart';
import 'package:woolet/features/category/state/categories_cubit.dart';
import 'package:woolet/features/transaction/models/transaction_draft.dart';
import 'package:woolet/features/transaction/widgets/transaction_accounts.dart';
import 'package:woolet/features/transaction/widgets/transaction_type_selector.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/amount_field.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';
import 'package:woolet/shared/widgets/date_selector.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/widgets/app_option_picker.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';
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
  static const TransactionAccount _primaryAccount = (
    name: 'Основной счёт',
    balance: '450\u00a0000 ₸',
  );
  static const TransactionAccount _secondaryAccount = (
    name: 'Накопительный',
    balance: '32\u00a0300 ₸',
  );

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
  String? _categoryId;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save(String? categoryId) {
    if (_type != TransactionType.transfer && categoryId == null) return;
    if (!_formKey.currentState!.validate()) return;

    final (source, destination) = _transferAccountsSwapped
        ? (_secondaryAccount, _primaryAccount)
        : (_primaryAccount, _secondaryAccount);

    Navigator.of(context).pop(
      TransactionDraft(
        type: _type,
        amountMinor: parseAmountMinor(_amount.text)!,
        categoryId: categoryId,
        date: _date,
        note: _note.text.trim(),
        transferAccounts: _type == TransactionType.transfer
            ? (from: source.name, to: destination.name)
            : null,
      ),
    );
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
    final canSave =
        categoryType == null ||
        (state.status == CategoriesStatus.ready && selectedId != null);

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
              currencySymbol: '₸',
              autofocus: true,
              validator: (input) => (parseAmountMinor(input ?? '') ?? 0) > 0
                  ? null
                  : 'Введите сумму больше нуля',
            ),
            const SizedBox(height: AppSpacings.space8),
            TransactionAccounts(
              primaryAccount: _primaryAccount,
              secondaryAccount: _secondaryAccount,
              isTransfer: _type == TransactionType.transfer,
              swapped: _transferAccountsSwapped,
              onSwap: () => setState(() {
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
                const Text('Нет категорий для этого типа операции.'),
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
      footer: SaveButton(onPressed: canSave ? () => _save(selectedId) : null),
    );
  }
}
