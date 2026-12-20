import 'package:flutter/material.dart';
import 'package:woolet/features/transaction/models/transaction_draft.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_segmented_control.dart';

/// Selects the type of a new transaction.
class TransactionTypeSelector extends StatelessWidget {
  const TransactionTypeSelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) => AppSegmentedControl(
    value: value,
    options: const {
      TransactionType.expense: (
        label: 'Расход',
        iconAsset: AppIcons.arrowUpRight,
      ),
      TransactionType.income: (
        label: 'Доход',
        iconAsset: AppIcons.arrowDownLeft,
      ),
      TransactionType.transfer: (
        label: 'Перевод',
        iconAsset: AppIcons.arrowLeftRight,
      ),
    },
    onChanged: onChanged,
  );
}
