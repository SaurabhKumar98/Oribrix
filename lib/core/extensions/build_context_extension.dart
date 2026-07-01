import 'package:flutter/material.dart';

extension BuildContextExtension on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  double get screenWidth => screenSize.width;

  double get screenHeight => screenSize.height;

  EdgeInsets get viewPadding => MediaQuery.paddingOf(this);

  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);

  bool get isKeyboardOpen => viewInsets.bottom > 0;

  bool get isSmallPhone => screenWidth < 360;

  bool get isPhone => screenWidth < 600;

  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;

  bool get isDesktop => screenWidth >= 1024;

  double responsive(double mobile, {double? tablet, double? desktop}) {
    if (isDesktop) {
      return desktop ?? tablet ?? mobile;
    }

    if (isTablet) {
      return tablet ?? mobile;
    }

    return mobile;
  }

  double wp(double percentage) {
    return screenWidth * (percentage / 100);
  }

  double hp(double percentage) {
    return screenHeight * (percentage / 100);
  }

  double sp(double size) {
    final scale = screenWidth / 375;

    final responsiveSize = size * scale;

    return responsiveSize.clamp(size * 0.85, size * 1.20);
  }

  double radius(double value) {
    final scale = screenWidth / 375;

    return (value * scale).clamp(value * 0.85, value * 1.15);
  }

  double spacing(double value) {
    final scale = screenWidth / 375;

    return (value * scale).clamp(value * 0.85, value * 1.25);
  }
}
