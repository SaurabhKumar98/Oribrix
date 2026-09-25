import 'package:flutter/material.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  // Brand
  final Color primary;
  final Color primaryContainer;
  final Color secondary;

  // Backgrounds
  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color cardBackground;

  // Borders & Divider
  final Color border;
  final Color divider;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color hintText;
  final Color disabledText;

  // Status
  final Color success;
  final Color darkGreen;
  final Color warning;
  final Color error;
  final Color info;

  // Generic
  final Color white;
  final Color black;
  final Color icon;
  final Color shadow;

  const AppThemeExtension({
    required this.primary,
    required this.primaryContainer,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.cardBackground,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.hintText,
    required this.disabledText,
    required this.success,
    required this.darkGreen,
    required this.warning,
    required this.error,
    required this.info,
    required this.white,
    required this.black,
    required this.icon,
    required this.shadow,
  });

  @override
  AppThemeExtension copyWith({
    Color? primary,
    Color? primaryContainer,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? surfaceSecondary,
    Color? cardBackground,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? hintText,
    Color? disabledText,
    Color? success,
    Color? darkGreen,
    Color? warning,
    Color? error,
    Color? info,
    Color? white,
    Color? black,
    Color? icon,
    Color? shadow,
  }) {
    return AppThemeExtension(
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      cardBackground: cardBackground ?? this.cardBackground,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      hintText: hintText ?? this.hintText,
      disabledText: disabledText ?? this.disabledText,
      success: success ?? this.success,
      darkGreen: darkGreen ?? this.darkGreen,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
      white: white ?? this.white,
      black: black ?? this.black,
      icon: icon ?? this.icon,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) {
      return this;
    }

    return AppThemeExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryContainer: Color.lerp(
        primaryContainer,
        other.primaryContainer,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSecondary: Color.lerp(
        surfaceSecondary,
        other.surfaceSecondary,
        t,
      )!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      hintText: Color.lerp(hintText, other.hintText, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      success: Color.lerp(success, other.success, t)!,
      darkGreen: Color.lerp(darkGreen, other.darkGreen, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      white: Color.lerp(white, other.white, t)!,
      black: Color.lerp(black, other.black, t)!,
      icon: Color.lerp(icon, other.icon, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}
