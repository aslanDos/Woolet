import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_spacings.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';

/// Shows the Home greeting alongside the notifications and profile actions.
class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    required this.displayName,
    this.hasUnreadNotifications = false,
    this.onNotificationsPressed,
    this.onProfilePressed,
    super.key,
  });

  final String displayName;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onProfilePressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Привет, $displayName! 👋',
                    style: textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: AppSpacings.space4),
                Text('Вот твоя финансовая сводка', style: textTheme.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacings.space12),
          AppCircleIconButton(
            iconAsset: AppIcons.bell,
            tooltip: 'Уведомления',
            showBadge: hasUnreadNotifications,
            onPressed: onNotificationsPressed,
          ),
          const SizedBox(width: AppSpacings.space4),
          AppCircleIconButton(
            iconAsset: AppIcons.userRound,
            tooltip: 'Профиль',
            onPressed: onProfilePressed,
          ),
        ],
      ),
    );
  }
}
