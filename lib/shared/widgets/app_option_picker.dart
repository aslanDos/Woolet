import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// An icon or a color swatch with the value returned on selection.
class AppPickerOption<T> {
  const AppPickerOption.icon({
    required this.value,
    required this.label,
    required String asset,
  }) : iconAsset = asset,
       swatch = null;

  const AppPickerOption.color({
    required this.value,
    required this.label,
    required ({Color ink, Color surface}) palette,
  }) : iconAsset = null,
       swatch = palette;

  final T value;
  final String label;
  final String? iconAsset;
  final ({Color ink, Color surface})? swatch;
}

/// Updates the selection as options pass through the center of the carousel.
class AppOptionPicker<T> extends StatefulWidget {
  const AppOptionPicker({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<AppPickerOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  State<AppOptionPicker<T>> createState() => _AppOptionPickerState<T>();
}

class _AppOptionPickerState<T> extends State<AppOptionPicker<T>> {
  late int _centeredIndex = _selectedIndex;
  late final _controller = PageController(
    initialPage: _centeredIndex,
    viewportFraction: 1 / 8,
    keepPage: false,
  );

  int get _selectedIndex {
    final index = widget.options.indexWhere(
      (option) => option.value == widget.selected,
    );
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(AppOptionPicker<T> oldWidget) {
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
    if (index == _centeredIndex || index >= widget.options.length) return;
    _centeredIndex = index;
    unawaited(HapticFeedback.selectionClick());
    widget.onChanged(widget.options[index].value);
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

    final selection = widget.options.isEmpty
        ? null
        : widget.options[_selectedIndex];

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
                  itemCount: widget.options.length,
                  onPageChanged: _selectCenteredPage,
                  itemBuilder: (context, index) {
                    final option = widget.options[index];
                    return _OptionTile(
                      label: option.label,
                      iconAsset: option.iconAsset,
                      swatch: option.swatch,
                      selected: option.value == widget.selected,
                      duration: duration,
                      onTap: () => _centerPage(index, duration),
                    );
                  },
                ),
              ),
            ),
            if (selection != null && selection.iconAsset != null)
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
                    selection.label,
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

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.iconAsset,
    required this.swatch,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final String? iconAsset;
  final ({Color ink, Color surface})? swatch;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final Widget content;
    if (iconAsset case final asset?) {
      content = SvgPicture.asset(
        asset,
        width: AppSizes.size22,
        height: AppSizes.size22,
        colorFilter: ColorFilter.mode(
          selected ? colors.tertiary : colors.onSurfaceVariant,
          BlendMode.srcIn,
        ),
        excludeFromSemantics: true,
      );
    } else {
      content = const SizedBox.shrink();
    }

    return Semantics(
      label: label,
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      child: Center(
        child: AnimatedSlide(
          offset: selected ? const Offset(0, -0.05) : Offset.zero,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: selected ? 1 : 0.8,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.size48),
              child: AspectRatio(
                aspectRatio: 1,
                child: Material(
                  animationDuration: duration,
                  color:
                      swatch?.surface ??
                      (selected
                          ? colors.secondaryContainer
                          : colors.surfaceContainer),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadiuses.radius12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    enableFeedback: false,
                    child: Center(child: content),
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
