import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget addressInputField(
  BuildContext context, {
  required String title,
  required String hint,
  int maxLines = 1,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  String? errorText,
  bool requiredField = false,
  required Function(String value) onChanged,
}) {
  final hasError = errorText != null && errorText.trim().isNotEmpty;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.bold,
              color: context.appTheme.black,
            ),
          ),
          if (requiredField)
            Padding(
              padding: EdgeInsets.only(left: context.wp(0.8)),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.error,
                ),
              ),
            ),
        ],
      ),

      SizedBox(height: context.hp(1)),

      TextField(
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        onChanged: onChanged,
        style: TextStyle(fontSize: context.sp(15), fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary,
          ),
          filled: true,
          fillColor: const Color(0xFFF7F7F7),
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.8),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide(
              color: hasError
                  ? context.appTheme.error
                  : context.appTheme.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),
            borderSide: BorderSide(
              color: hasError
                  ? context.appTheme.error
                  : context.appTheme.primary,
              width: 1.4,
            ),
          ),
        ),
      ),

      if (hasError) ...[
        SizedBox(height: context.hp(0.7)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
          child: Text(
            errorText,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w500,
              color: context.appTheme.error,
            ),
          ),
        ),
      ],
    ],
  );
}
