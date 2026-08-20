import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget forgotPasswordTitle(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Forgot Password?',
        style: TextStyle(
          fontSize: context.sp(25),
          fontWeight: FontWeight.w800,
          color: context.appTheme.textPrimary,
        ),
      ),

      SizedBox(height: context.hp(0.5)),

      Text(
        'Reset your password securely using your registered email or phone number.',
        style: TextStyle(
          fontSize: context.sp(15),
          fontWeight: FontWeight.w500,
          color: context.appTheme.textSecondary,
        ),
      ),
    ],
  );
}
