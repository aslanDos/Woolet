import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/navigation/app_section.dart';
import 'package:woolet/shared/constants/app_constants.dart';

const _tabPillWidth = 56.0;
const _tabTransitionCurve = Curves.easeOutCubic;

// Keep the slide, pill and tab colors on the same timing.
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

/// Slide adjacent screens together while keeping every branch mounted.
class AppTabStack extends StatefulWidget {
  const AppTabStack({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  State<AppTabStack> createState() => _AppTabStackState();
}

class _AppTabStackState extends State<AppTabStack>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  // Logical offsets in screen widths at the start of the current slide.
  Map<int, double> _starts = {};
  double _distance = 0;

  double get _shift =>
      _distance * _tabTransitionCurve.transform(_controller.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = _tabTransitionDuration(context);
    if (_controller.duration == Duration.zero) _controller.value = 1;
  }

  @override
  void didUpdateWidget(AppTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index ||
        _controller.duration == Duration.zero) {
      return;
    }
    // Keep partially visible pages in place when another tap interrupts a slide.
    final shift = _shift;
    final positions = _controller.isCompleted
        ? {oldWidget.index: 0.0}
        : <int, double>{
            for (final entry in _starts.entries)
              if ((entry.value - shift).abs() < 1)
                entry.key: entry.value - shift,
          };
    positions.putIfAbsent(widget.index, () {
      if (widget.index > oldWidget.index) {
        return positions.values.reduce(math.max) + 1;
      }
      return positions.values.reduce(math.min) - 1;
    });
    _starts = positions;
    _distance = positions[widget.index]!;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final shift = _controller.isCompleted ? 0.0 : _shift;
      final direction = Directionality.of(context) == TextDirection.rtl
          ? -1.0
          : 1.0;
      return ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final (i, child) in widget.children.indexed)
              _branch(i, child, shift, direction),
          ],
        ),
      );
    },
  );

  Widget _branch(int index, Widget child, double shift, double direction) {
    final selected = index == widget.index;
    final offset = _controller.isCompleted
        ? (selected ? 0.0 : null)
        : _starts[index];
    final x = offset == null ? 0.0 : (offset - shift) * direction;
    return Offstage(
      offstage: offset == null || x.abs() >= 1,
      child: TickerMode(
        enabled: selected,
        child: ExcludeFocus(
          excluding: !selected,
          child: ExcludeSemantics(
            excluding: !selected,
            child: IgnorePointer(
              ignoring: !selected,
              child: FractionalTranslation(
                translation: Offset(x, 0),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
