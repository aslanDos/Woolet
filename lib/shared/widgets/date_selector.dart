import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_selection_row.dart';

class DateSelector extends StatelessWidget {
  const DateSelector({
    required this.date,
    required this.onPressed,
    this.compact = false,
    super.key,
  });

  final bool compact;
  final DateTime date;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd.MM.yyyy').format(date);
    final isToday = DateUtils.isSameDay(date, DateTime.now());

    return AppSelectionRow(
      leading: const AppRowIcon(asset: AppIcons.calendarDays),
      compact: compact,
      label: !compact && isToday ? 'Сегодня, $formattedDate' : formattedDate,
      onPressed: onPressed,
    );
  }
}
