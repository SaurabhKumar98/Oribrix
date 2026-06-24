import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_assets.dart';
import 'app_svg.dart';

class AppLogo extends StatelessWidget {
  final double size;

  final bool showShadow;

  final EdgeInsetsGeometry? padding;

  const AppLogo({
    super.key,
    this.size = 90,
    this.showShadow = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: const AppSvg(asset: AppAssets.logo),
    );
  }
}
