import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

InputDecoration forgotPasswordDecoration(
  BuildContext context, {
  required String hint,
  String? errorText,
}) {
  return InputDecoration(
    hintText: hint,
    errorText: errorText,
    hintStyle: TextStyle(
      fontSize: context.sp(14),
      fontWeight: FontWeight.w500,
      color: context.appTheme.textSecondary,
    ),
    filled: true,
    fillColor: context.appTheme.white,
    contentPadding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.7),
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: context.appTheme.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: context.appTheme.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: context.appTheme.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: context.appTheme.primary),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.radius(14)),
      borderSide: BorderSide(color: context.appTheme.primary, width: 1.5),
    ),
  );
}
