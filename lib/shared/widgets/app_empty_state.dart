import 'package:flutter/material.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Centres a short message and the Woolet fox in the available content area.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.message,
    this.showMascot = true,
    super.key,
  });

  final String message;
  final bool showMascot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacings.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacings.space12,
          children: [
            if (showMascot)
              Image.asset(
                'assets/mascots/woolet_empty_fox.png',
                width: AppSizes.size120,
                height: AppSizes.size120,
                cacheWidth:
                    (AppSizes.size120 * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                excludeFromSemantics: true,
              ),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
