import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget signUpTextField(
  BuildContext context, {
  required String hint,
  required ValueChanged<String> onChanged,
  TextInputType? keyboardType,
  bool isPincode = false,
  String? errorText,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        keyboardType: keyboardType,
        maxLength: isPincode ? 6 : null,
        onChanged: onChanged,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.w600,
          color: context.appTheme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: context.sp(13.5),
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
          counterText: '',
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
            borderSide: BorderSide(
              color: errorText != null
                  ? Colors.red.shade400
                  : context.appTheme.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
            borderSide: BorderSide(
              color: errorText != null
                  ? Colors.red.shade500
                  : context.appTheme.primary,
              width: 1.5,
            ),
          ),
        ),
      ),

      if (errorText != null && errorText.isNotEmpty) ...[
        SizedBox(height: context.hp(0.6)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(15),
              color: Colors.red.shade600,
            ),
            SizedBox(width: context.wp(1.2)),
            Expanded(
              child: Text(
                errorText,
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade600,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}
