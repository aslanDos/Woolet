import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// A form row with an optional leading icon or a centered value and suffix.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    this.leading,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.done,
    super.key,
  }) : centeredSuffix = null,
       style = null,
       autofocus = false,
       showCursor = true;

  const AppTextField.centered({
    required this.controller,
    required this.label,
    required String suffix,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.style,
    this.autofocus = false,
    this.showCursor = true,
    super.key,
  }) : centeredSuffix = suffix,
       leading = null,
       textInputAction = TextInputAction.done;

  final TextEditingController controller;
  final String label;
  final Widget? leading;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final String? centeredSuffix;
  final TextStyle? style;
  final bool autofocus;
  final bool showCursor;

  static const _shape = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadiuses.radius14)),
    borderSide: BorderSide.none,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.titleSmall;

    if (centeredSuffix case final suffix?) {
      return _CenteredInput(field: this, suffix: suffix);
    }

    return TextFormField(
      controller: controller,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      textInputAction: textInputAction,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: textStyle,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: textStyle?.copyWith(color: colors.onSurfaceVariant),
        filled: true,
        fillColor: colors.surface,
        border: _shape,
        enabledBorder: _shape,
        focusedBorder: _shape.copyWith(
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        disabledBorder: _shape,
        errorBorder: _shape.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: _shape.copyWith(
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.size52),
        prefixIconConstraints: const BoxConstraints(minHeight: AppSizes.size52),
        prefixIcon: leading == null
            ? null
            : Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSpacings.space16,
                  // Material 3 adds 4 px between a prefix icon and the input text.
                  end: theme.useMaterial3
                      ? AppSpacings.space6
                      : AppSpacings.space10,
                ),
                child: Center(widthFactor: 1, heightFactor: 1, child: leading),
              ),
      ),
    );
  }
}

class _CenteredInput extends StatefulWidget {
  const _CenteredInput({required this.field, required this.suffix});

  final AppTextField field;
  final String suffix;

  @override
  State<_CenteredInput> createState() => _CenteredInputState();
}

class _CenteredInputState extends State<_CenteredInput> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = widget.field.style ?? theme.textTheme.titleSmall;

    return FormField<String>(
      initialValue: widget.field.controller.text,
      validator: widget.field.validator,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFieldTapRegion(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _focusNode.requestFocus,
              child: ListenableBuilder(
                listenable: _focusNode,
                builder: (context, child) => DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadiuses.radius14),
                    border: _focusNode.hasFocus
                        ? Border.all(color: colors.outlineVariant)
                        : field.hasError
                        ? Border.all(color: colors.error)
                        : null,
                    color: colors.surface,
                  ),
                  child: child,
                ),
                child: Container(
                  constraints: const BoxConstraints(minHeight: AppSizes.size52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacings.space12,
                    vertical: AppSpacings.space8,
                  ),
                  child: Center(
                    child: IntrinsicWidth(
                      child: Semantics(
                        label: widget.field.label,
                        child: TextField(
                          controller: widget.field.controller,
                          focusNode: _focusNode,
                          autofocus: widget.field.autofocus,
                          showCursor: widget.field.showCursor,
                          onTapOutside: (_) => _focusNode.unfocus(),
                          keyboardType: widget.field.keyboardType,
                          inputFormatters: widget.field.inputFormatters,
                          textInputAction: widget.field.textInputAction,
                          onChanged: field.didChange,
                          style: style,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            suffixText: '\u00a0${widget.suffix}',
                            suffixStyle: style,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (field.errorText case final error?)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacings.space4),
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
