import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

InputDecoration inputDecoration(
  BuildContext context, {
  required String hintText,
  required IconData icon,
  bool selected = false,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: context.appTheme.textSecondary,
      fontSize: context.sp(13),
    ),
    prefixIcon: Icon(
      icon,
      color: context.appTheme.textSecondary.withValues(alpha: 0.8),
    ),

    suffixIcon: selected
        ? Icon(Icons.check_circle, color: context.appTheme.primary)
        : null,

    filled: true,

    fillColor: context.appTheme.background,

    contentPadding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.8),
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
  );
}
