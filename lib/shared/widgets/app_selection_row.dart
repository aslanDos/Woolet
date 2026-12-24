import 'package:flutter/material.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_trailing_chevron.dart';

/// Displays the current value of a form selector.
class AppSelectionRow extends StatelessWidget {
  const AppSelectionRow({
    required this.leading,
    required this.label,
    this.onPressed,
    this.compact = false,
    super.key,
  });

  final bool compact;
  final Widget leading;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        disabledBackgroundColor: colors.surface,
        disabledForegroundColor: colors.onSurface,
        textStyle: theme.textTheme.titleSmall,
        minimumSize: const Size(0, AppSizes.size52),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiuses.radius14),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacings.space8 : AppSpacings.space16,
          vertical: AppSpacings.space10,
        ),
      ),
      child: Row(
        children: [
          if (compact)
            Expanded(
              child: FittedBox(
                alignment: AlignmentDirectional.centerStart,
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    leading,
                    const SizedBox(width: AppSpacings.space6),
                    Text(label),
                  ],
                ),
              ),
            )
          else ...[
            leading,
            const SizedBox(width: AppSpacings.space10),
            Expanded(child: Text(label)),
          ],
          if (onPressed != null) const AppTrailingChevron(),
        ],
      ),
    );
  }
}
