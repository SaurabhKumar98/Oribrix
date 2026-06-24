import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';

class AppDividerWithText extends StatelessWidget {
  final String text;

  final double spacing;

  const AppDividerWithText({super.key, this.text = 'OR', this.spacing = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.border, thickness: 1, height: 1),
        ),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const Expanded(
          child: Divider(color: AppColors.border, thickness: 1, height: 1),
        ),
      ],
    );
  }
}
