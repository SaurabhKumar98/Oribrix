import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';

class AppTextButton extends StatelessWidget {
  final String text;

  final VoidCallback? onTap;

  final Color? color;

  final double fontSize;

  final FontWeight fontWeight;

  final TextDecoration? decoration;

  const AppTextButton({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(
          12,
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 4,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: color ?? AppColors.primary,
              fontSize: fontSize,
              fontWeight: fontWeight,
              decoration: decoration,
            ),
          ),
        ),
      ),
    );
  }
}