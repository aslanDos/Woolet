import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/shared/constants/app_constants.dart';

typedef AppIconOption = ({String asset, String label});

/// Groups share one horizontal scroll area and grow in columns of up to three.
class AppIconPicker<T> extends StatefulWidget {
  const AppIconPicker({
    required this.groups,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Map<String, Map<T, AppIconOption>> groups;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  State<AppIconPicker<T>> createState() => _AppIconPickerState<T>();
}

class _AppIconPickerState<T> extends State<AppIconPicker<T>> {
  static const _tile = AppSizes.size48;
  static const _gap = AppSpacings.space4;
  static const _padding = AppSpacings.space12;
  static const _rows = 3;
  static const _stride = _tile + _gap;
  static const _groupGap = AppSpacings.space24;

  int _columns(int count) => (count / _rows).ceil();
  double _width(int count) => _columns(count) * _stride - _gap;

  late final _controller = ScrollController(
    initialScrollOffset: _selectedOffset,
    keepScrollOffset: false,
  );

  double get _selectedOffset {
    var offset = 0.0;
    for (final group in widget.groups.values) {
      if (group.isEmpty) continue;
      final index = group.keys.toList().indexOf(widget.selected);
      if (index >= 0) {
        // Keep the group title visible unless the selected column is far away.
        final column = index % _columns(group.length);
        return offset + (column > 2 ? column - 2 : 0) * _stride;
      }
      offset += _width(group.length) + _groupGap;
    }
    return 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium!;
    final titleHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.5;
    final groups = widget.groups.entries
        .where((e) => e.value.isNotEmpty)
        .toList();
    if (groups.isEmpty) return const SizedBox.shrink();
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadiuses.radius14),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height:
            _rows * _stride -
            _gap +
            2 * _padding +
            titleHeight +
            AppSpacings.space8,
        child: ListView.separated(
          padding: const EdgeInsets.all(_padding),
          controller: _controller,
          scrollDirection: Axis.horizontal,
          itemCount: groups.length,
          separatorBuilder: (_, _) => const SizedBox(width: _groupGap),
          itemBuilder: (context, index) {
            final group = groups[index];
            return SizedBox(
              width: _width(group.value.length),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: titleHeight,
                    child: Semantics(
                      header: true,
                      child: Text(
                        group.key,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacings.space8),
                  Wrap(
                    spacing: _gap,
                    runSpacing: _gap,
                    children: [
                      for (final option in group.value.entries)
                        SizedBox.square(
                          dimension: _tile,
                          child: _IconTile(
                            option: option.value,
                            selected: widget.selected == option.key,
                            onTap: () {
                              if (widget.selected == option.key) return;
                              HapticFeedback.selectionClick();
                              widget.onChanged(option.key);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = selected ? colors.tertiary : colors.onSurfaceVariant;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Tooltip(
        message: option.label,
        child: Material(
          animationDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150),
          color: selected ? colors.secondaryContainer : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadiuses.radius12),
            side: selected ? BorderSide(color: color) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            enableFeedback: false,
            child: Center(
              child: SvgPicture.asset(
                option.asset,
                width: AppSizes.size22,
                height: AppSizes.size22,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
