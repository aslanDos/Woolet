import 'package:flutter/material.dart';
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

typedef _TransactionCategory = ({String label, String iconAsset});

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

  static const _expenseCategories = <_TransactionCategory>[
    (label: 'Еда', iconAsset: AppIcons.utensils),
    (label: 'Транспорт', iconAsset: AppIcons.carFront),
    (label: 'Жильё', iconAsset: AppIcons.house),
    (label: 'Покупки', iconAsset: AppIcons.shoppingBag),
    (label: 'Развлечения', iconAsset: AppIcons.gamepad),
    (label: 'Здоровье', iconAsset: AppIcons.heart),
    (label: 'Подписки', iconAsset: AppIcons.squarePlay),
    (label: 'Другое', iconAsset: AppIcons.ellipsis),
  ];
  static const _incomeCategories = <_TransactionCategory>[
    (label: 'Зарплата', iconAsset: AppIcons.banknote),
    (label: 'Подарки', iconAsset: AppIcons.gift),
    (label: 'Другое', iconAsset: AppIcons.ellipsis),
  ];
  static const _transferCategory = (
    label: 'Перевод',
    iconAsset: AppIcons.arrowLeftRight,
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
  _TransactionCategory _category = _expenseCategories.first;
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  List<_TransactionCategory> get _categories => switch (_type) {
    TransactionType.expense => _expenseCategories,
    TransactionType.income => _incomeCategories,
    TransactionType.transfer => const [_transferCategory],
  };

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final (source, destination) = _transferAccountsSwapped
        ? (_secondaryAccount, _primaryAccount)
        : (_primaryAccount, _secondaryAccount);

    Navigator.of(context).pop(
      TransactionDraft(
        type: _type,
        amountMinor: parseAmountMinor(_amount.text)!,
        category: _category.label,
        iconAsset: _category.iconAsset,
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
  Widget build(BuildContext context) => AppFormSheet(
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
                _category = _categories.first;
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
          if (_type != TransactionType.transfer) ...[
            AppOptionPicker(
              key: ValueKey(_type),
              options: [
                for (final category in _categories)
                  AppPickerOption.icon(
                    value: category,
                    label: category.label,
                    asset: category.iconAsset,
                  ),
              ],
              selected: _category,
              onChanged: (category) => setState(() => _category = category),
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
    footer: SaveButton(onPressed: _save),
  );
}
