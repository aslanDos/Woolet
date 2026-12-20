import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';
import 'package:woolet/shared/widgets/app_trailing_chevron.dart';

class DateSelector extends StatelessWidget {
  const DateSelector({required this.date, required this.onPressed, super.key});

  final DateTime date;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final formattedDate = DateFormat('dd.MM.yyyy').format(date);
    final isToday = DateUtils.isSameDay(date, DateTime.now());

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        textStyle: theme.textTheme.titleSmall,
        minimumSize: const Size(0, AppSizes.size52),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiuses.radius14),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacings.space16,
          vertical: AppSpacings.space10,
        ),
      ),
      child: Row(
        children: [
          const AppRowIcon(asset: AppIcons.calendarDays),
          const SizedBox(width: AppSpacings.space10),
          Expanded(
            child: Text(isToday ? 'Сегодня, $formattedDate' : formattedDate),
          ),
          const AppTrailingChevron(),
        ],
      ),
    );
  }
}
