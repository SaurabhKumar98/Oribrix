import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
          color: isPrimary ? context.appTheme.primary : context.appTheme.border,
          borderRadius: BorderRadius.circular(context.radius(40)),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 4),
              color: context.appTheme.primary.withValues(alpha: 0.25),
              blurRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
              color: isPrimary
                  ? context.appTheme.white
                  : context.appTheme.textPrimary,
            ),
          ),
        ),
      ),
    ),
  );
}
