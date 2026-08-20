import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:pinput/pinput.dart';

PinTheme forgotPasswordpinTheme(
  BuildContext context, {
  bool focused = false,
  bool submitted = false,
  bool error = false,
}) {
  Color borderColor = context.appTheme.border;

  if (focused) {
    borderColor = context.appTheme.primary;
  }

  if (submitted) {
    borderColor = context.appTheme.primary;
  }

  if (error) {
    borderColor = context.appTheme.primary;
  }

  return PinTheme(
    width: context.wp(12),
    height: context.hp(6.5),
    textStyle: TextStyle(
      fontSize: context.sp(20),
      fontWeight: FontWeight.w700,
      color: context.appTheme.textPrimary,
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(12)),
      border: Border.all(
        color: borderColor,
        width: focused || submitted ? 1.5 : 1,
      ),
    ),
  );
}
