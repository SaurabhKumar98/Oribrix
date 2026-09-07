import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget forgotPasswordButton(
  BuildContext context, {
  required String text,
  required bool loading,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: context.hp(6.5),
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.appTheme.primary,
        foregroundColor: context.appTheme.white,
        disabledBackgroundColor: context.appTheme.primary.withValues(
          alpha: 0.6,
        ),
        disabledForegroundColor: context.appTheme.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radius(14)),
        ),
      ),
      child: loading
          ? SizedBox(
              width: context.wp(5),
              height: context.wp(5),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: context.appTheme.white,
              ),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w700,
              ),
            ),
    ),
  );
}
