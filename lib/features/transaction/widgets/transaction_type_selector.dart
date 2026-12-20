import 'package:flutter/cupertino.dart' show CupertinoSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/features/transaction/models/transaction_draft.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const types = TransactionType.values;

    Widget segment(TransactionType type) {
      final (label, icon) = switch (type) {
        TransactionType.expense => ('Расход', AppIcons.arrowUpRight),
        TransactionType.income => ('Доход', AppIcons.arrowDownLeft),
        TransactionType.transfer => ('Перевод', AppIcons.arrowLeftRight),
      };
      final selected = value == type;

      return Container(
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: AppSizes.size36),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacings.space4,
          vertical: AppSpacings.space4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              icon,
              width: AppSizes.size14,
              height: AppSizes.size14,
              colorFilter: ColorFilter.mode(
                selected ? colors.primary : colors.onSurface,
                BlendMode.srcIn,
              ),
              excludeFromSemantics: true,
            ),
            const SizedBox(width: AppSpacings.space4),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: selected ? colors.primary : colors.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiuses.radius18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacings.space3),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                alignment: AlignmentDirectional(
                  2 * value.index / (types.length - 1) - 1,
                  0,
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : kThemeAnimationDuration,
                curve: Curves.easeOutCubic,
                child: FractionallySizedBox(
                  widthFactor: 1 / types.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppRadiuses.radius14),
                    ),
                  ),
                ),
              ),
            ),
            CupertinoSegmentedControl<TransactionType>(
              groupValue: value,
              onValueChanged: onChanged,
              padding: EdgeInsets.zero,
              borderColor: Colors.transparent,
              selectedColor: Colors.transparent,
              unselectedColor: Colors.transparent,
              pressedColor: Colors.transparent,
              children: {for (final type in types) type: segment(type)},
            ),
          ],
        ),
      ),
    );
  }
}
