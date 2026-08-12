import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget orderActionButton(
  BuildContext context, {
  required String text,
  required bool isPrimary,
  VoidCallback? onTap,
  bool isLoading = false,
}) {
  return GestureDetector(
    onTap: isLoading ? null : onTap,
    child: Container(
      height: context.hp(5),
      decoration: BoxDecoration(
        color: isPrimary
            ? context.appTheme.primary
            : context.appTheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(context.radius(40)),
      ),
      child: Center(
        child: isLoading
            ? SizedBox(
                height: context.wp(4.5),
                width: context.wp(4.5),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: isPrimary
                      ? context.appTheme.white
                      : context.appTheme.primary,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isPrimary) ...[
                    Icon(
                      Icons.refresh,
                      color: context.appTheme.white,
                      size: context.sp(18),
                    ),
                    SizedBox(width: context.wp(2)),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                      color: isPrimary
                          ? context.appTheme.white
                          : context.appTheme.textPrimary,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}
