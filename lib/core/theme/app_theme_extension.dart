import 'package:flutter/material.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color primaryContainer;
  final Color navy;
  final Color secondary;

  final Color purple;
  final Color purpleLight;
  final Color purpleDark;

  final Color accentOrange;
  final Color accentTeal;
  final Color accentRose;
  final Color accentSky;

  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color cardBackground;
  final Color border;
  final Color divider;

  final Color textPrimary;
  final Color textSecondary;
  final Color hintText;
  final Color disabledText;

  final Color success;
  final Color darkGreen;
  final Color warning;
  final Color error;
  final Color info;

  final Color white;
  final Color black;
  final Color icon;
  final Color shadow;

  const AppThemeExtension({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.primaryContainer,
    required this.navy,
    required this.secondary,
    required this.purple,
    required this.purpleLight,
    required this.purpleDark,
    required this.accentOrange,
    required this.accentTeal,
    required this.accentRose,
    required this.accentSky,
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
    Color? primaryDark,
    Color? primaryLight,
    Color? primaryContainer,
    Color? navy,
    Color? secondary,
    Color? purple,
    Color? purpleLight,
    Color? purpleDark,
    Color? accentOrange,
    Color? accentTeal,
    Color? accentRose,
    Color? accentSky,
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
      primaryDark: primaryDark ?? this.primaryDark,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      navy: navy ?? this.navy,
      secondary: secondary ?? this.secondary,
      purple: purple ?? this.purple,
      purpleLight: purpleLight ?? this.purpleLight,
      purpleDark: purpleDark ?? this.purpleDark,
      accentOrange: accentOrange ?? this.accentOrange,
      accentTeal: accentTeal ?? this.accentTeal,
      accentRose: accentRose ?? this.accentRose,
      accentSky: accentSky ?? this.accentSky,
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
    if (other is! AppThemeExtension) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppThemeExtension(
      primary: l(primary, other.primary),
      primaryDark: l(primaryDark, other.primaryDark),
      primaryLight: l(primaryLight, other.primaryLight),
      primaryContainer: l(primaryContainer, other.primaryContainer),
      navy: l(navy, other.navy),
      secondary: l(secondary, other.secondary),
      purple: l(purple, other.purple),
      purpleLight: l(purpleLight, other.purpleLight),
      purpleDark: l(purpleDark, other.purpleDark),
      accentOrange: l(accentOrange, other.accentOrange),
      accentTeal: l(accentTeal, other.accentTeal),
      accentRose: l(accentRose, other.accentRose),
      accentSky: l(accentSky, other.accentSky),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceSecondary: l(surfaceSecondary, other.surfaceSecondary),
      cardBackground: l(cardBackground, other.cardBackground),
      border: l(border, other.border),
      divider: l(divider, other.divider),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      hintText: l(hintText, other.hintText),
      disabledText: l(disabledText, other.disabledText),
      success: l(success, other.success),
      darkGreen: l(darkGreen, other.darkGreen),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      info: l(info, other.info),
      white: l(white, other.white),
      black: l(black, other.black),
      icon: l(icon, other.icon),
      shadow: l(shadow, other.shadow),
    );
  }
}