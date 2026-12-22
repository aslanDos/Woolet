import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';

/// Opens a form on the root navigator and returns its result, if submitted.
Future<T?> showAppFormSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: false,
  builder: builder,
);

/// Keeps the header and footer visible while the form body scrolls.
class AppFormSheet extends StatelessWidget {
  const AppFormSheet({
    required this.title,
    required this.body,
    this.preferredHeight,
    this.headerAction,
    this.bodyHeader,
    this.scrollController,
    this.footer,
    super.key,
  });

  final String title;

  /// Omit to fit the sheet to its content up to the available height.
  final double? preferredHeight;
  final Widget body;
  final Widget? headerAction;
  final Widget? bodyHeader;
  final ScrollController? scrollController;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return SizedBox(
      height: preferredHeight == null ? null : preferredHeight! + keyboardInset,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: SafeArea(
          top: false,
          bottom: footer != null,
          minimum: EdgeInsets.only(
            bottom: keyboardInset > 0 ? AppSpacings.space12 : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacings.space16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: AppSizes.size24,
                  child: Center(
                    child: SizedBox(
                      width: AppSizes.size32,
                      height: AppSizes.size4,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color:
                              theme.bottomSheetTheme.dragHandleColor ??
                              colors.outline,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Закрыть',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: SvgPicture.asset(
                        AppIcons.close,
                        width: AppSizes.size18,
                        height: AppSizes.size18,
                        colorFilter: ColorFilter.mode(
                          colors.onSurface,
                          BlendMode.srcIn,
                        ),
                        excludeFromSemantics: true,
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: theme.textTheme.subtitle,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(width: AppSizes.size48, child: headerAction),
                  ],
                ),
                if (bodyHeader case final header?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacings.space8),
                    child: header,
                  ),
                Flexible(
                  fit: preferredHeight == null ? FlexFit.loose : FlexFit.tight,
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      controller: scrollController,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: preferredHeight == null
                              ? 0
                              : constraints.maxHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacings.space8,
                          ),
                          child: SafeArea(
                            top: false,
                            left: false,
                            right: false,
                            bottom: footer == null,
                            child: body,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (footer case final footer?) ...[
                  const SizedBox(height: AppSpacings.space8),
                  footer,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
