import 'package:flutter/material.dart';

/// Palette values used to build the light and dark schemes.
/// In widgets, read colors from [ThemeData.colorScheme] so they follow the
/// active theme. Use the raw brand colors for fixed-brand artwork.
abstract final class AppColors {
  // Brand and light surfaces from the Woolet UI kit.
  static const primary = Color(0xFFFF7A00);
  static const primaryLight = Color(0xFFFFB04D);
  static const secondary = Color(0xFFFFE0C2);
  static const background = Color(0xFFFFF7F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFFFF2E6);
  static const textPrimary = Color(0xFF3B1E0F);
  static const textSecondary = Color(0xFF8B6F63);

  // Use stronger ink for small labels and links over tinted surfaces.
  static const secondaryInk = Color(0xFF785A4D);
  static const actionInk = Color(0xFFA74400);
  static const border = Color(0xFFF0D9CA);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFE5DF);

  // Warm neutrals keep page, card, and raised surfaces distinct in dark mode.
  static const darkBackground = Color(0xFF1D120D);
  static const darkSurface = Color(0xFF281A13);
  static const darkSurfaceAlt = Color(0xFF332219);
  static const darkSurfaceRaised = Color(0xFF3E2A20);
  static const darkTextPrimary = Color(0xFFFFEDE1);
  static const darkTextSecondary = Color(0xFFE1C4B4);
  static const darkOutline = Color(0xFFA88A7C);
  static const darkBorder = Color(0xFF614639);
  static const darkContainer = Color(0xFF65320D);
  static const darkError = Color(0xFFFFB4AB);
  static const darkErrorContainer = Color(0xFF601410);
}

/// Extra semantic colors for feedback and finance UI.
/// Read these with AppStatusColors.of(context). Put the foreground on its
/// matching background for banners and badges. Use ColorScheme.error and
/// errorContainer for failed operations and destructive actions.
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.success,
    required this.successBackground,
    required this.warning,
    required this.warningBackground,
    required this.info,
    required this.infoBackground,
  });

  static const light = AppStatusColors(
    success: Color(0xFF25662A),
    successBackground: Color(0xFFEAF5E6),
    warning: Color(0xFF885300),
    warningBackground: Color(0xFFFFEBC9),
    info: Color(0xFF165695),
    infoBackground: Color(0xFFE8F1FF),
  );

  static const dark = AppStatusColors(
    success: Color(0xFFACE0AB),
    successBackground: Color(0xFF1B3D22),
    warning: Color(0xFFFFD38D),
    warningBackground: Color(0xFF4B310B),
    info: Color(0xFFB9D8FF),
    infoBackground: Color(0xFF1D3856),
  );

  final Color success;
  final Color successBackground;
  final Color warning;
  final Color warningBackground;
  final Color info;
  final Color infoBackground;

  static AppStatusColors of(BuildContext context) =>
      Theme.of(context).extension<AppStatusColors>()!;

  @override
  AppStatusColors copyWith({
    Color? success,
    Color? successBackground,
    Color? warning,
    Color? warningBackground,
    Color? info,
    Color? infoBackground,
  }) => AppStatusColors(
    success: success ?? this.success,
    successBackground: successBackground ?? this.successBackground,
    warning: warning ?? this.warning,
    warningBackground: warningBackground ?? this.warningBackground,
    info: info ?? this.info,
    infoBackground: infoBackground ?? this.infoBackground,
  );

  @override
  AppStatusColors lerp(covariant AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      successBackground: Color.lerp(
        successBackground,
        other.successBackground,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBackground: Color.lerp(
        warningBackground,
        other.warningBackground,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      infoBackground: Color.lerp(infoBackground, other.infoBackground, t)!,
    );
  }
}
