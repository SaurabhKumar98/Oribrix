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
  required Function(String value) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,

    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.bold,
          color: context.appTheme.black,
        ),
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
            color: context.appTheme.textSecondary,
            fontSize: context.sp(14),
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

            borderSide: BorderSide(color: context.appTheme.border),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),

            borderSide: BorderSide(color: context.appTheme.error, width: 1.4),
          ),
        ),
      ),
    ],
  );
}
