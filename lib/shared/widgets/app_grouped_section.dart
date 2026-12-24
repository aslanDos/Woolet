import 'package:flutter/material.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/widgets/app_category_card.dart';

/// A single surface for a short list of icon rows.
class AppGroupedSection extends StatelessWidget {
  const AppGroupedSection({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return _GroupSurface(
      first: true,
      last: true,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const _RowDivider(),
          child,
        ],
      ],
    );
  }
}

/// Builds one slice of a group in a ListView or SliverList.
class AppGroupedItem extends StatelessWidget {
  const AppGroupedItem({
    required this.index,
    required this.count,
    required this.child,
    super.key,
  }) : assert(index >= 0 && index < count);

  final int index;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => _GroupSurface(
    first: index == 0,
    last: index == count - 1,
    children: [if (index > 0) const _RowDivider(), child],
  );
}

class _GroupSurface extends StatelessWidget {
  const _GroupSurface({
    required this.first,
    required this.last,
    required this.children,
  });

  final bool first;
  final bool last;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadiuses.radius18);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.vertical(
        top: first ? radius : Radius.zero,
        bottom: last ? radius : Radius.zero,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 0.5,
    indent: AppCategoryCard.labelIndent,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
