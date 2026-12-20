import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/features/account/models/account.dart';

extension AccountPalette on AccountColor {
  String get label => switch (this) {
    AccountColor.orange => 'Оранжевый',
    AccountColor.peach => 'Персиковый',
    AccountColor.sand => 'Песочный',
    AccountColor.green => 'Зелёный',
    AccountColor.blue => 'Голубой',
    AccountColor.rose => 'Розовый',
  };

  ({Color ink, Color surface}) palette(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = AppStatusColors.of(context);
    return switch (this) {
      AccountColor.orange => (ink: colors.onPrimary, surface: colors.primary),
      AccountColor.peach => (
        ink: colors.onSecondaryContainer,
        surface: colors.secondaryContainer,
      ),
      AccountColor.sand => (
        ink: status.warning,
        surface: status.warningBackground,
      ),
      AccountColor.green => (
        ink: status.success,
        surface: status.successBackground,
      ),
      AccountColor.blue => (ink: status.info, surface: status.infoBackground),
      AccountColor.rose => (
        ink: colors.onErrorContainer,
        surface: colors.errorContainer,
      ),
    };
  }
}
