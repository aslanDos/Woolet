import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/widgets/app_text_field.dart';

/// Edits an amount with the currency directly after the number.
class AmountField extends StatelessWidget {
  const AmountField({
    required this.controller,
    required this.currencySymbol,
    this.validator,
    this.autofocus = false,
    this.label = 'Сумма',
    this.compact = false,
    this.signed = false,
    super.key,
  });

  final TextEditingController controller;
  final String currencySymbol;
  final FormFieldValidator<String>? validator;
  final bool autofocus;
  final String label;
  final bool compact;
  final bool signed;

  static final _leadingZeros = RegExp(r'^-?0+(?=\d)');
  static final _amountFormatter = TextInputFormatter.withFunction((old, next) {
    if (!next.composing.isCollapsed) return next;
    if (next.text.isEmpty) {
      return const TextEditingValue(
        text: '0',
        selection: TextSelection.collapsed(offset: 1),
      );
    }
    final signLength = next.text.startsWith('-') ? 1 : 0;
    if (next.text.startsWith(RegExp(r'[.,]'), signLength)) {
      return next.replaced(TextRange.collapsed(signLength), '0');
    }
    final zeros = _leadingZeros.firstMatch(next.text);
    return zeros == null
        ? next
        : next.replaced(TextRange(start: signLength, end: zeros.end), '');
  });

  @override
  Widget build(BuildContext context) => AppTextField.centered(
    controller: controller,
    label: label,
    suffix: currencySymbol,
    validator: validator,
    autofocus: autofocus,
    showCursor: compact,
    style: compact ? null : Theme.of(context).textTheme.amountLarge,
    keyboardType: TextInputType.numberWithOptions(
      decimal: true,
      signed: signed,
    ),
    inputFormatters: [_amountFormatter],
  );
}
