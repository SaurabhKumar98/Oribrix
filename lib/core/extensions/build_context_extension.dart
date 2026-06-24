import 'package:flutter/material.dart';
import 'package:housizy/core/theme/app_theme_extension.dart';

extension BuildContextExtension on BuildContext {
  double get screenWidth =>
      MediaQuery.sizeOf(this).width;

  double get screenHeight =>
      MediaQuery.sizeOf(this).height;

  double adaptiveFont(
    double size,
  ) {
    final scale = screenWidth / 390;
    return size * scale.clamp(
      0.85,
      1.15,
    );
  }

  double scaleWidth(
    double value,
  ) {
    return (screenWidth / 390) * value;
  }

  double scaleHeight(
    double value,
  ) {
    return (screenHeight / 844) * value;
  }

  AppThemeExtension get appTheme =>
      Theme.of(this)
          .extension<AppThemeExtension>()!;
}