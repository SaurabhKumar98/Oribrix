import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
        color: context.appTheme.primary.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: context.appTheme.primary, size: context.sp(28)),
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
