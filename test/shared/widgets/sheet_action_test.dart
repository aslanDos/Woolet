import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/theme/app_theme.dart';
import 'package:woolet/shared/widgets/app_circle_icon_button.dart';
import 'package:woolet/shared/widgets/app_delete_button.dart';

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('sheet actions in ${theme.brightness}', (tester) async {
      final colors = theme.colorScheme;
      var added = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: AppCircleIconButton.add(
                    colors: colors,
                    tooltip: 'Добавить',
                    onPressed: () => added = true,
                  ),
                ),
                SizedBox(
                  width: 48,
                  child: AppDeleteButton(
                    tooltip: 'Удалить',
                    message: 'Удалить счёт?',
                    onDelete: () async {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      void check(String label, Color background, Color foreground) {
        final button = find.ancestor(
          of: find.byTooltip(label),
          matching: find.byType(IconButton),
        );
        final circle = find.descendant(
          of: button,
          matching: find.byType(Material),
        );
        final icon = find.descendant(
          of: button,
          matching: find.byType(SvgPicture),
        );
        expect(tester.getSize(button), const Size.square(48));
        final shape = tester.widget<Material>(circle).shape!;
        final outline = shape.getOuterPath(tester.getRect(circle));
        expect(outline.getBounds().size, const Size.square(36));
        expect(tester.getSize(icon), const Size.square(18));
        expect(tester.widget<Material>(circle).color, background);
        expect(
          tester.widget<SvgPicture>(icon).colorFilter,
          ColorFilter.mode(foreground, BlendMode.srcIn),
        );
      }

      check('Добавить', colors.primary, colors.onPrimary);
      check('Удалить', colors.error, colors.onError);
      await tester.tapAt(
        tester.getCenter(find.byTooltip('Добавить')) + const Offset(0, 22),
      );
      expect(added, isTrue);
    });
  }
}
