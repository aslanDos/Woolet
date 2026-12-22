import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/shared/formatters/amount_parser.dart';
import 'package:woolet/shared/widgets/amount_field.dart';

void main() {
  for (final signed in [false, true]) {
    testWidgets('amount input with signed=$signed', (tester) async {
      final controller = TextEditingController(text: '0');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AmountField(
              controller: controller,
              currencySymbol: '₸',
              signed: signed,
            ),
          ),
        ),
      );
      Future<void> check(String input, String expected) async {
        await tester.enterText(find.byType(EditableText), input);
        expect(controller.text, expected, reason: input);
      }

      await check('045', '45');
      for (final invalid in [
        '0rt4t45',
        '45₸',
        '1-2',
        '1,2.3',
        '1.234',
        '1234567890123',
      ]) {
        await check(invalid, '45');
      }
      await check('-15', signed ? '-15' : '45');
      await check('', '0');
      await check(',5', '0,5');
      await check('12.', '12.');
      await check('12.35', '12.35');
      await check('1000', '1 000');
      await check('1 0000', '10 000');
      await check('1000000', '1 000 000');
      expect(controller.selection.extentOffset, 9);
      await check('1\u00a0234\u202f567,89', '1 234 567,89');
      expect(parseAmountMinor(controller.text), 123456789);
      await check('123456789012.34', '123 456 789 012.34');
      if (signed) {
        await check('-0,05', '-0,05');
        await check('-1234567,89', '-1 234 567,89');
      }

      final minor = signed ? -123456789 : 123456789;
      final initial = formatAmountInput(minor);
      expect(initial, signed ? '-1 234 567,89' : '1 234 567,89');
      expect(parseAmountMinor(initial), minor);

      await check('12345', '12 345');
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '129 345',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(controller.text, '129 345');
      expect(controller.selection.extentOffset, 3);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '129345',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      expect(controller.text, '129 345');
      expect(controller.selection.extentOffset, 3);
    });
  }
}
