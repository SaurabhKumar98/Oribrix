import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget signUpTextField(
  BuildContext context, {
  bool isPincode = false,
  required String hint,
  required Function(String value) onChanged,
  TextInputType keyboardType = TextInputType.text,
}) {
  return Container(
    height: context.hp(6.6),
    padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Center(
      child: TextField(
        maxLength: isPincode ? 6 : null,
        keyboardType: isPincode ? TextInputType.number : keyboardType,
        cursorColor: context.appTheme.primary,
        style: TextStyle(fontSize: context.sp(16), fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          counterText: "",
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w500,
            color: context.appTheme.hintText,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          isCollapsed: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: onChanged,
      ),
    ),
  );
}
