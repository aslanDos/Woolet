import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:woolet/app/theme/app_text_theme.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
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
  static final _input = RegExp(r'^\d{0,12}(?:[.,]\d{0,2})?$');

  static final _spaces = RegExp(r'[ \u00a0\u202f]');

  TextEditingValue _formatAmount(TextEditingValue old, TextEditingValue next) {
    final raw = next.text.replaceAll(_spaces, '');
    final signLength = signed && raw.startsWith('-') ? 1 : 0;
    if (!_input.hasMatch(raw.substring(signLength))) return old;
    if (!next.composing.isCollapsed) return next;
    if (raw.isEmpty) {
      return const TextEditingValue(
        text: '0',
        selection: TextSelection.collapsed(offset: 1),
      );
    }

    final needsZero = raw.startsWith(RegExp(r'[.,]'), signLength);
    final zeros = _leadingZeros.firstMatch(raw);
    final removed = zeros == null ? 0 : zeros.end - signLength;
    final normalized = raw.replaceRange(
      signLength,
      signLength + removed,
      needsZero ? '0' : '',
    );
    final formatted = groupAmountDigits(normalized);

    // Anchor each selection endpoint to the digits before it, ignoring spaces.
    int remap(int offset) {
      if (offset < 0) return offset;
      final before = next.text
          .substring(0, offset)
          .replaceAll(_spaces, '')
          .length;
      if (before <= signLength) return before;
      var position = (before - removed).clamp(signLength, normalized.length);
      if (needsZero) position++;
      for (var i = 0; i < position; i++) {
        if (formatted[i] == ' ') position++;
      }
      return position;
    }

    return TextEditingValue(
      text: formatted,
      selection: next.selection.copyWith(
        baseOffset: remap(next.selection.baseOffset),
        extentOffset: remap(next.selection.extentOffset),
      ),
    );
  }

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
    inputFormatters: [TextInputFormatter.withFunction(_formatAmount)],
  );
}
