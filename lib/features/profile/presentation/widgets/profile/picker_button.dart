import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget pickerButton(
  BuildContext context, {
  required IconData icon,
  required String title,
  required Future<void> Function()? onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(vertical: context.hp(2)),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: context.sp(28)),
          SizedBox(height: context.hp(.8)),
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
