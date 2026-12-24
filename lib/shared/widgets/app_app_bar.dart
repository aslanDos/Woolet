import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({required this.title, this.subtitle, this.action, super.key});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (subtitle case final text?)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: Theme.of(context).textTheme.caption),
            ),
        ],
      ),
      actions: [
        if (action case final button?) ...[
          button,
          const SizedBox(width: AppSpacings.space8),
        ],
      ],
    );
  }
}
