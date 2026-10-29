import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/theme/app_theme_extension.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',

    scaffoldBackgroundColor: AppColors.background,

    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.white,
      error: AppColors.error,
    ),

   extensions: const [
  AppThemeExtension(
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primaryLight: AppColors.primaryLight,
    primaryContainer: AppColors.primaryContainer,
    navy: AppColors.navy,
    secondary: AppColors.secondary,

    purple: AppColors.purple,
    purpleLight: AppColors.purpleLight,
    purpleDark: AppColors.purpleDark,

    accentOrange: AppColors.accentOrange,
    accentTeal: AppColors.accentTeal,
    accentRose: AppColors.accentRose,
    accentSky: AppColors.accentSky,

    background: AppColors.background,
    surface: AppColors.white,
    surfaceSecondary: AppColors.surfaceSecondary,
    cardBackground: AppColors.white,
    border: AppColors.border,
    divider: AppColors.divider,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    hintText: AppColors.hintText,
    disabledText: AppColors.disabledText,
    success: AppColors.success,
    darkGreen: AppColors.darkGreen,
    warning: AppColors.warning,
    error: AppColors.error,
    info: AppColors.info,
    white: AppColors.white,
    black: AppColors.black,
    icon: AppColors.icon,
    shadow: AppColors.shadow,
  ),
],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,

      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.border),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.error),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: AppColors.error, width: 1.2),
      ),
    ),
  );
}