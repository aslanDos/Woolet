import 'package:flutter/cupertino.dart' show CupertinoSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

typedef AppSegmentOption = ({String label, String iconAsset});

/// A segmented control with one sliding selection highlight.
class AppSegmentedControl<T extends Object> extends StatelessWidget {
  const AppSegmentedControl({
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final T value;
  final Map<T, AppSegmentOption> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedIndex = options.keys.toList().indexOf(value);
    assert(options.length > 1 && selectedIndex >= 0);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiuses.radius18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacings.space3),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                alignment: AlignmentDirectional(
                  2 * selectedIndex / (options.length - 1) - 1,
                  0,
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : kThemeAnimationDuration,
                curve: Curves.easeOutCubic,
                child: FractionallySizedBox(
                  widthFactor: 1 / options.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(AppRadiuses.radius14),
                    ),
                  ),
                ),
              ),
            ),
            CupertinoSegmentedControl<T>(
              groupValue: value,
              onValueChanged: onChanged,
              padding: EdgeInsets.zero,
              borderColor: Colors.transparent,
              selectedColor: Colors.transparent,
              unselectedColor: Colors.transparent,
              pressedColor: Colors.transparent,
              children: {
                for (final entry in options.entries)
                  entry.key: _SegmentOption(
                    option: entry.value,
                    selected: entry.key == value,
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({required this.option, required this.selected});

  final AppSegmentOption option;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      alignment: Alignment.center,
      constraints: const BoxConstraints(minHeight: AppSizes.size36),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacings.space4,
        vertical: AppSpacings.space4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            option.iconAsset,
            width: AppSizes.size14,
            height: AppSizes.size14,
            colorFilter: ColorFilter.mode(
              selected ? colors.primary : colors.onSurface,
              BlendMode.srcIn,
            ),
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppSpacings.space4),
          Flexible(
            child: Text(
              option.label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: selected ? colors.primary : colors.onSurface,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
