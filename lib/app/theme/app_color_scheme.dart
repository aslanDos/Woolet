import 'package:flutter/material.dart';
import 'package:woolet/app/theme/app_colors.dart';

/// Maps the Woolet palette to Material roles for use by widgets and themes.
abstract final class AppColorScheme {
  static final light = ColorScheme.fromSeed(seedColor: AppColors.primary)
      .copyWith(
        // Primary actions and selected controls. Pair primary with onPrimary.
        primary: AppColors.primary,
        onPrimary: AppColors.textPrimary,
        primaryContainer: AppColors.primaryLight,
        onPrimaryContainer: AppColors.textPrimary,
        // Use secondaryContainer for tonal buttons, filters, and navigation.
        secondary: AppColors.secondary,
        onSecondary: AppColors.textPrimary,
        secondaryContainer: AppColors.secondary,
        onSecondaryContainer: AppColors.textPrimary,
        // Tertiary is the stronger accent for text links and selected labels.
        tertiary: AppColors.actionInk,
        onTertiary: AppColors.surface,
        // Use surface for cards, surfaceContainerLow for pages, and
        // surfaceContainer for filled inputs and raised sections.
        surface: AppColors.surface,
        surfaceDim: AppColors.secondary,
        surfaceBright: AppColors.surface,
        surfaceContainerLowest: AppColors.surface,
        surfaceContainerLow: AppColors.background,
        surfaceContainer: AppColors.surfaceAlt,
        surfaceContainerHigh: Color(0xFFFFEBDD),
        surfaceContainerHighest: AppColors.secondary,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.secondaryInk,
        outline: AppColors.textSecondary,
        outlineVariant: AppColors.border,
        error: AppColors.error,
        onError: AppColors.surface,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.error,
        surfaceTint: Colors.transparent,
      );

  static final dark =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.primaryLight,
        onPrimary: AppColors.darkBackground,
        primaryContainer: AppColors.darkContainer,
        onPrimaryContainer: AppColors.secondary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.darkBackground,
        secondaryContainer: AppColors.darkContainer,
        onSecondaryContainer: AppColors.secondary,
        tertiary: AppColors.primaryLight,
        onTertiary: AppColors.darkBackground,
        surface: AppColors.darkSurface,
        surfaceDim: AppColors.darkBackground,
        surfaceBright: AppColors.darkSurfaceRaised,
        surfaceContainerLowest: AppColors.darkBackground,
        surfaceContainerLow: AppColors.darkBackground,
        surfaceContainer: AppColors.darkSurfaceAlt,
        surfaceContainerHigh: AppColors.darkSurfaceRaised,
        surfaceContainerHighest: Color(0xFF4D3428),
        onSurface: AppColors.darkTextPrimary,
        onSurfaceVariant: AppColors.darkTextSecondary,
        outline: AppColors.darkOutline,
        outlineVariant: AppColors.darkBorder,
        error: AppColors.darkError,
        onError: AppColors.darkErrorContainer,
        errorContainer: AppColors.darkErrorContainer,
        onErrorContainer: AppColors.darkError,
        surfaceTint: Colors.transparent,
      );
}
