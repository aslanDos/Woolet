import 'package:flutter/material.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Titles a top-level tab and reserves room for its optional action.
class AppTabHeader extends StatelessWidget {
  const AppTabHeader({required this.title, this.action, super.key});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.size48),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
          ),
          if (action case final action?) ...[
            const SizedBox(width: AppSpacings.space12),
            action,
          ],
        ],
      ),
    ),
  );
}
