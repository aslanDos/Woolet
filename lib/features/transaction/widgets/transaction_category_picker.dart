import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

typedef TransactionCategory = ({String label, String iconAsset});

/// Selects the category centered in a horizontal carousel.
class TransactionCategoryPicker extends StatefulWidget {
  const TransactionCategoryPicker({
    required this.categories,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<TransactionCategory> categories;
  final TransactionCategory selected;
  final ValueChanged<TransactionCategory> onChanged;

  @override
  State<TransactionCategoryPicker> createState() =>
      _TransactionCategoryPickerState();
}

class _TransactionCategoryPickerState extends State<TransactionCategoryPicker> {
  late int _centeredIndex = _selectedIndex;
  late final _controller = PageController(
    initialPage: _centeredIndex,
    viewportFraction: 1 / 8,
    keepPage: false,
  );

  int get _selectedIndex {
    final index = widget.categories.indexOf(widget.selected);
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(TransactionCategoryPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex == _centeredIndex) return;

    // Apply external selection changes after the new pages have been laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final index = _selectedIndex;
      if (index == _centeredIndex) return;
      _centeredIndex = index;
      _controller.jumpToPage(index);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectCenteredPage(int index) {
    if (index == _centeredIndex) return;
    _centeredIndex = index;
    unawaited(HapticFeedback.selectionClick());
    widget.onChanged(widget.categories[index]);
  }

  void _centerPage(int index, Duration duration) {
    if (duration == Duration.zero) {
      _controller.jumpToPage(index);
    } else {
      unawaited(
        _controller.animateToPage(
          index,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : kThemeAnimationDuration;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiuses.radius14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacings.space12),
        child: Column(
          children: [
            SizedBox(
              height: AppSizes.size54,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0, 0.08, 0.92, 1],
                ).createShader(bounds),
                child: PageView.builder(
                  controller: _controller,
                  allowImplicitScrolling: true,
                  itemCount: widget.categories.length,
                  onPageChanged: _selectCenteredPage,
                  itemBuilder: (context, index) {
                    final category = widget.categories[index];
                    return _CategoryTile(
                      category: category,
                      selected: widget.selected == category,
                      duration: duration,
                      onTap: () => _centerPage(index, duration),
                    );
                  },
                ),
              ),
            ),
            ExcludeSemantics(
              child: AnimatedSwitcher(
                duration: duration,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.25),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  widget.selected.label,
                  key: ValueKey(widget.selected),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.tertiary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final TransactionCategory category;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: category.label,
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      child: Center(
        child: AnimatedSlide(
          offset: selected ? const Offset(0, -0.05) : Offset.zero,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: selected ? 1 : 0.9,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.size48),
              child: AspectRatio(
                aspectRatio: 1,
                child: Material(
                  animationDuration: duration,
                  color: selected
                      ? colors.secondaryContainer
                      : colors.surfaceContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadiuses.radius12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    enableFeedback: false,
                    child: Center(
                      child: SvgPicture.asset(
                        category.iconAsset,
                        width: AppSizes.size22,
                        height: AppSizes.size22,
                        colorFilter: ColorFilter.mode(
                          selected ? colors.tertiary : colors.onSurfaceVariant,
                          BlendMode.srcIn,
                        ),
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
