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
  final theme = context.appTheme;
  final radius = BorderRadius.circular(context.radius(12));

  return Material(
    color: isPrimary ? theme.primary : theme.white,
    borderRadius: radius,
    child: InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: radius,
      child: Container(
        height: context.hp(5.2),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: isPrimary
              ? null
              : Border.all(color: theme.primary.withValues(alpha: 0.5)),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  height: context.wp(4.5),
                  width: context.wp(4.5),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isPrimary ? theme.white : theme.primary,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isPrimary
                          ? Icons.refresh_rounded
                          : Icons.visibility_outlined,
                      color: isPrimary ? theme.white : theme.primary,
                      size: context.sp(17),
                    ),
                    SizedBox(width: context.wp(1.8)),
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w700,
                        color: isPrimary ? theme.white : theme.primary,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}
