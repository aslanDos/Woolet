import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/features/transaction/widgets/transaction_card.dart';
import 'package:woolet/shared/icons/app_icons.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Manrope');
    for (final weight in ['regular', 'medium', 'semibold', 'bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/manrope/manrope-$weight.ttf'),
      );
    }
    await loader.load();
  });

  testWidgets('transfer uses space available before amount', (tester) async {
    const subtitle = 'Сегодня · Freedom → Kaspi';
    for (final (width, amount) in [
      (398.0, '500 ₸'),
      (288.0, '+ 999 999 999 999,99 ₸'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: TransactionCard(
                onTap: () {},
                title: 'Перевод',
                dateAndAccount: subtitle,
                amount: amount,
                iconAsset: AppIcons.arrowLeftRight,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final caption = tester.getRect(find.text(subtitle));
      final sum = tester.getRect(find.text(amount));
      expect(caption.right, lessThanOrEqualTo(sum.left - 6));
      if (width == 398) {
        expect(caption.height, lessThan(20));
        expect(tester.getSize(find.byType(TransactionCard)).height, 64);
      }
    }
  });
}
