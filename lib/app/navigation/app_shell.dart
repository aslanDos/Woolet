import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/shared/constants/app_constants.dart';

const _tabPillWidth = 56.0;
const _tabTransitionCurve = Curves.easeOutCubic;

// Keep the pill and tab colors on the same timing.
Duration _tabTransitionDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 220);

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
              child: Stack(
                children: [
                  Positioned(
                    top: AppSpacings.space14,
                    left: 0,
                    right: 0,
                    child: _TabIndicator(index: navigationShell.currentIndex),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final section in AppSection.values)
                        Expanded(
                          child: _Tab(
                            key: ValueKey(section),
                            section: section,
                            selected:
                                section.index == navigationShell.currentIndex,
                            // Restore the last route when returning to a tab.
                            onTap: () =>
                                navigationShell.goBranch(section.index),
                          ),
                        ),
                    ],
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

class _TabIndicator extends StatelessWidget {
  const _TabIndicator({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final tabCount = AppSection.values.length;

    // Move a tab-width slot so the pill stays centered under each icon.
    return IgnorePointer(
      child: AnimatedAlign(
        alignment: AlignmentDirectional(2 * index / (tabCount - 1) - 1, 0),
        duration: _tabTransitionDuration(context),
        curve: _tabTransitionCurve,
        child: FractionallySizedBox(
          widthFactor: 1 / tabCount,
          child: Center(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                shape: const StadiumBorder(),
              ),
              child: const SizedBox(
                width: _tabPillWidth,
                height: AppSizes.size32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatefulWidget {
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
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  bool _hasFocus = false;
  bool _showFocusHighlight = false;

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    final selected = widget.selected;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final labelStyle = theme.textTheme.labelMedium!.copyWith(letterSpacing: 0);

    // Expose one tab node with a label, selection state, and activation action.
    return Semantics(
      role: SemanticsRole.tab,
      label: section.label,
      selected: selected,
      focusable: true,
      focused: _hasFocus,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: FocusableActionDetector(
        includeFocusSemantics: false,
        mouseCursor: SystemMouseCursors.click,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        onFocusChange: (focused) => setState(() => _hasFocus = focused),
        onShowFocusHighlight: (show) =>
            setState(() => _showFocusHighlight = show),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacings.space14,
              bottom: AppSpacings.space6,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1.0 : 0.0),
              duration: _tabTransitionDuration(context),
              curve: _tabTransitionCurve,
              child: SvgPicture.asset(
                section.iconAsset,
                width: AppSizes.size24,
                height: AppSizes.size24,
              ),
              builder: (context, selection, icon) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: _tabPillWidth,
                    height: AppSizes.size32,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      // Keep a visible focus ring for keyboard navigation.
                      shape: StadiumBorder(
                        side: _showFocusHighlight
                            ? BorderSide(color: colors.tertiary, width: 2)
                            : BorderSide.none,
                      ),
                    ),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        Color.lerp(
                          colors.outline,
                          colors.onSecondaryContainer,
                          selection,
                        )!,
                        BlendMode.srcIn,
                      ),
                      child: icon!,
                    ),
                  ),
                  const SizedBox(height: AppSpacings.space4),
                  Text(
                    section.label,
                    style: labelStyle.copyWith(
                      color: Color.lerp(
                        colors.onSurfaceVariant,
                        colors.onSurface,
                        selection,
                      ),
                      fontWeight: FontWeight.lerp(
                        FontWeight.w400,
                        FontWeight.w700,
                        selection,
                      ),
                    ),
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
