import 'package:flutter/material.dart';
import 'package:housizy/core/theme/app_theme_extension.dart';

extension ThemeContextExtension on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>()!;
}