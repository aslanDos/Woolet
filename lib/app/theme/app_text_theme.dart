import 'package:flutter/material.dart';

/// Use Theme.of(context).textTheme to pick up Manrope and the active colors.
abstract final class AppTextTheme {
  static const fontFamily = 'Manrope';

  static TextTheme build(TextTheme base, ColorScheme colors) {
    final text = base.apply(
      bodyColor: colors.onSurface,
      displayColor: colors.onSurface,
    );

    return text.copyWith(
      // H1: top-level screen titles.
      headlineLarge: text.headlineLarge!.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
      ),
      // H2: section titles within a screen.
      headlineSmall: text.headlineSmall!.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      // H3: titles inside cards, dialogs, and bottom sheets.
      titleLarge: text.titleLarge!.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      // Subtitle: list rows, app bars, and compact section headers.
      titleMedium: text.titleMedium!.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      // Compact subtitle: group labels and titles in dense rows.
      titleSmall: text.titleSmall!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      // Large body: expanded descriptions and introductory copy.
      bodyLarge: text.bodyLarge!.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ),
      // Body: descriptions and the default reading size.
      bodyMedium: text.bodyMedium!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      // Caption: dates, hints, and secondary metadata.
      bodySmall: text.bodySmall!.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: colors.onSurfaceVariant,
      ),
      // Labels: use large for buttons and medium for chips and navigation.
      labelLarge: text.labelLarge!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: text.labelMedium!.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Woolet styles read from the active theme via Theme.of(context).textTheme.
extension AppTextStyles on TextTheme {
  /// Reading text and short descriptions.
  TextStyle get body => bodyMedium!;

  /// App bar titles, list item headings, and compact section headers.
  TextStyle get subtitle => titleMedium!;

  /// Dates, hints, and secondary metadata.
  TextStyle get caption => bodySmall!;

  /// Main balance and totals that anchor a screen.
  TextStyle get amountLarge => _amount(headlineLarge!);

  /// Account balances and totals inside cards.
  TextStyle get amountMedium => _amount(titleLarge!);

  /// Amounts in transaction rows and dense lists.
  TextStyle get amountSmall => _amount(bodyMedium!);

  // Equal-width digits keep changing balances and right-aligned amounts steady.
  TextStyle _amount(TextStyle base) => base.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
