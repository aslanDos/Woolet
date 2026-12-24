import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/app/theme/app_theme_cubit.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_grouped_section.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';
import 'package:woolet/shared/widgets/app_form_sheet.dart';

Future<void> showThemeSheet(BuildContext context) => showAppFormSheet<void>(
  context: context,
  builder: (_) => const _ThemeSheet(),
);

class _ThemeSheet extends StatelessWidget {
  const _ThemeSheet();

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AppThemeCubit>().state;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget option(ThemeMode mode, String label, String icon) {
      final selected = mode == current;
      return Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        button: true,
        child: AppCategoryCard.row(
          iconAsset: icon,
          iconColor: selected ? colors.tertiary : colors.onSurfaceVariant,
          iconBackgroundColor: selected
              ? colors.secondaryContainer
              : colors.surfaceContainer,
          onTap: () {
            context.read<AppThemeCubit>().setMode(mode);
            Navigator.of(context).pop();
          },
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
              if (selected)
                SvgPicture.asset(
                  AppIcons.check,
                  width: AppSizes.size20,
                  height: AppSizes.size20,
                  colorFilter: ColorFilter.mode(
                    colors.tertiary,
                    BlendMode.srcIn,
                  ),
                  excludeFromSemantics: true,
                ),
            ],
          ),
        ),
      );
    }

    return AppFormSheet(
      title: 'Тема',
      body: AppGroupedSection(
        children: [
          option(ThemeMode.system, 'Системная', AppIcons.smartphone),
          option(ThemeMode.light, 'Светлая', AppIcons.sun),
          option(ThemeMode.dark, 'Тёмная', AppIcons.moon),
        ],
      ),
    );
  }
}
