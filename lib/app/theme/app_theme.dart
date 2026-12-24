import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:woolet/app/theme/app_color_scheme.dart';
import 'package:woolet/app/theme/app_colors.dart';
import 'package:woolet/app/theme/app_page_transitions.dart';
import 'package:woolet/app/theme/app_text_theme.dart';

abstract final class AppTheme {
  static final _light = _build(AppColorScheme.light, AppStatusColors.light);
  static final _dark = _build(AppColorScheme.dark, AppStatusColors.dark);

  static ThemeData light() => _light;
  static ThemeData dark() => _dark;

  /// Apply to a FilledButton that confirms a destructive operation.
  static ButtonStyle dangerButtonStyle(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    );
  }

  static ThemeData _build(ColorScheme colors, AppStatusColors statusColors) {
    final isDark = colors.brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitions(),
          TargetPlatform.iOS: AppPageTransitions(),
        },
      ),
      colorScheme: colors,
      fontFamily: AppTextTheme.fontFamily,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.black.withValues(alpha: 0.08),
      scaffoldBackgroundColor: colors.surfaceContainerLow,
      dividerColor: colors.outlineVariant,
      extensions: [statusColors],
    );
    final text = AppTextTheme.build(base.textTheme, colors);

    // Use 12 for controls, 16 for cards, and 24 for large overlays.
    const controlRadius = BorderRadius.all(Radius.circular(12));
    const cardRadius = BorderRadius.all(Radius.circular(16));
    const overlayRadius = BorderRadius.all(Radius.circular(24));
    const pill = StadiumBorder();
    final inputBorder = OutlineInputBorder(
      borderRadius: controlRadius,
      borderSide: BorderSide(color: colors.outline),
    );

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surfaceContainerLow,
        foregroundColor: colors.onSurface,
        titleTextStyle: text.titleMedium,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      // TextField and DropdownMenu share this base shape and focus treatment.
      inputDecorationTheme: InputDecorationThemeData(
        floatingLabelBehavior: FloatingLabelBehavior.never,
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        hintStyle: text.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
      ),
      // FilledButton is the primary action. Use FilledButton.tonal for a
      // secondary action and OutlinedButton for a bordered alternative.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size(64, 48),
          shape: pill,
          elevation: 0,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outline),
          minimumSize: const Size(64, 48),
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.tertiary,
          textStyle: text.labelLarge,
        ),
      ),
      // Use ChoiceChip for exclusive filters and FilterChip for multiple
      // selections. Material supplies the selected and disabled colors.
      chipTheme: ChipThemeData(shape: pill),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.secondaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium!.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceContainerHighest,
        circularTrackColor: colors.surfaceContainerHighest,
        borderRadius: controlRadius,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(borderRadius: overlayRadius),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBackgroundColor: colors.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        showDragHandle: true,
        dragHandleColor: colors.outline,
      ),
      // Use the default SnackBar for neutral feedback. For a status message,
      // use AppStatusColors or the scheme's error roles for the color pair.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceContainerHigh,
        contentTextStyle: text.bodyMedium,
        actionTextColor: colors.tertiary,
        shape: const RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    );
  }
}
