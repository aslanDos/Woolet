import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:woolet/app/theme/app_palette.dart';
import 'package:woolet/app/theme/app_theme.dart';

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    testWidgets('distinct, legible accents in ${theme.brightness}', (
      tester,
    ) async {
      await tester.pumpWidget(Theme(data: theme, child: const SizedBox()));
      final context = tester.element(find.byType(SizedBox));
      final inks = <Color>{};
      for (final color in AppPaletteColor.values) {
        final palette = color.palette(context);
        expect(inks.add(palette.ink), isTrue, reason: color.name);
        final ink = palette.ink.computeLuminance() + 0.05;
        final surface = palette.surface.computeLuminance() + 0.05;
        final contrast = theme.brightness == Brightness.light
            ? surface / ink
            : ink / surface;
        expect(contrast, greaterThanOrEqualTo(3), reason: color.name);
      }
    });
  }
}
