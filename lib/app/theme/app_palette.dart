import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_colors.dart';

/// Accent colors available in finance forms.
enum AppPaletteColor {
  orange('Оранжевый'),
  peach('Персиковый'),
  sand('Песочный'),
  green('Зелёный'),
  blue('Голубой'),
  rose('Розовый');

  const AppPaletteColor(this.label);

  final String label;

  ({Color ink, Color surface}) palette(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    return switch (this) {
      AppPaletteColor.orange => (
        ink: colors.onPrimary,
        surface: colors.primary,
      ),
      AppPaletteColor.peach => (
        ink: colors.onSecondaryContainer,
        surface: colors.secondaryContainer,
      ),
      AppPaletteColor.sand => (
        ink: status.warning,
        surface: status.warningBackground,
      ),
      AppPaletteColor.green => (
        ink: status.success,
        surface: status.successBackground,
      ),
      AppPaletteColor.blue => (
        ink: status.info,
        surface: status.infoBackground,
      ),
      AppPaletteColor.rose => (
        ink: colors.onErrorContainer,
        surface: colors.errorContainer,
      ),
    };
  }
}
