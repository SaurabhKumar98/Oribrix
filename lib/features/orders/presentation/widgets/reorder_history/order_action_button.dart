import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget orderActionButton(
  BuildContext context, {
  required String text,
  required bool isPrimary,
  VoidCallback? onTap,
}) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: context.hp(5),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(context.radius(40)),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 4),
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 1
            )
          ]
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: isPrimary ? Colors.white : const Color(0xFF1D1D1D),
            ),
          ),
        ),
      ),
    ),
  );
}
