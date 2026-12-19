import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Hosts the shared navigation bar around the currently visible tab.
/// GoRouter owns the selected tab and keeps each tab's navigation stack.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacings.space8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacings.space8),
            child: Semantics(
              role: SemanticsRole.tabBar,
              container: true,
              explicitChildNodes: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in AppSection.values)
                    Expanded(
                      child: _Tab(
                        key: ValueKey(section),
                        section: section,
                        selected: section.index == navigationShell.currentIndex,
                        // Restore the last route when returning to a tab.
                        onTap: () => navigationShell.goBranch(section.index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.section,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium!.copyWith(
      color: selected ? colors.onSurface : colors.onSurfaceVariant,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
      letterSpacing: 0,
    );

    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        label: section.label,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacings.space14,
                bottom: AppSpacings.space6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
                    width: 56,
                    height: AppSizes.size32,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: selected
                          ? colors.secondaryContainer
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: SvgPicture.asset(
                      section.iconAsset,
                      width: AppSizes.size24,
                      height: AppSizes.size24,
                      colorFilter: ColorFilter.mode(
                        selected ? colors.onSecondaryContainer : colors.outline,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacings.space4),
                  Text(
                    section.label,
                    style: labelStyle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
