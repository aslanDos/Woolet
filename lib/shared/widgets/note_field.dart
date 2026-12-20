import 'package:flutter/material.dart';
import 'package:woolet/shared/constants/app_constants.dart';
import 'package:woolet/shared/icons/app_icons.dart';
import 'package:woolet/shared/widgets/app_row_icon.dart';

class NoteField extends StatelessWidget {
  const NoteField({required this.controller, super.key});

  final TextEditingController controller;

  static const _shape = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadiuses.radius14)),
    borderSide: BorderSide.none,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.titleSmall;

    return TextFormField(
      controller: controller,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: TextInputAction.done,
      style: textStyle,
      decoration: InputDecoration(
        labelText: 'Заметка (необязательно)',
        labelStyle: textStyle?.copyWith(color: colors.onSurfaceVariant),
        filled: true,
        fillColor: colors.surface,
        border: _shape,
        enabledBorder: _shape,
        focusedBorder: _shape.copyWith(
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        disabledBorder: _shape,
        errorBorder: _shape,
        focusedErrorBorder: _shape,
        prefixIconConstraints: const BoxConstraints(minHeight: AppSizes.size52),
        prefixIcon: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacings.space16,
            // Material 3 adds 4 px between a prefix icon and the input text.
            end: theme.useMaterial3 ? AppSpacings.space6 : AppSpacings.space10,
          ),
          child: const Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AppRowIcon(asset: AppIcons.stickyNote),
          ),
        ),
      ),
    );
  }
}
