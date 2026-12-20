import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/constants/app_constants.dart';

/// Edits an amount with the currency directly after the number.
class AmountField extends StatefulWidget {
  const AmountField({
    required this.controller,
    required this.currencySymbol,
    this.validator,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;
  final String currencySymbol;
  final FormFieldValidator<String>? validator;
  final bool autofocus;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  static final _leadingZeros = RegExp(r'^0+(?=\d)');
  static final _amountFormatter = TextInputFormatter.withFunction((old, next) {
    if (!next.composing.isCollapsed) return next;
    if (next.text.isEmpty) {
      return const TextEditingValue(
        text: '0',
        selection: TextSelection.collapsed(offset: 1),
      );
    }
    if (next.text.startsWith('.') || next.text.startsWith(',')) {
      return next.replaced(const TextRange.collapsed(0), '0');
    }
    final zeros = _leadingZeros.firstMatch(next.text);
    return zeros == null
        ? next
        : next.replaced(TextRange(start: 0, end: zeros.end), '');
  });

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
    final style = theme.textTheme.amountLarge;

    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator,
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
                        : null,
                    color: colors.surface,
                  ),
                  child: child,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacings.space12,
                    vertical: AppSpacings.space8,
                  ),
                  child: Center(
                    child: IntrinsicWidth(
                      child: Semantics(
                        label: 'Сумма',
                        child: TextField(
                          controller: widget.controller,
                          focusNode: _focusNode,
                          autofocus: widget.autofocus,
                          showCursor: false,
                          onTapOutside: (_) => _focusNode.unfocus(),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [_amountFormatter],
                          onChanged: field.didChange,
                          style: style,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            suffixText: '\u00a0${widget.currencySymbol}',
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
