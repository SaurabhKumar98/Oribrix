import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget addressInputField(
  BuildContext context, {
  required String title,
  required String hint,
  int maxLines = 1,
  TextInputType? keyboardType,
  required Function(String value) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,

    children: [
      Text(
        title,

        style: TextStyle(
          fontSize: context.sp(12),
          fontWeight: FontWeight.w700,
          color: const Color(0xFF7A7A7A),
          letterSpacing: 1,
        ),
      ),

      SizedBox(height: context.hp(1)),

      TextField(
        keyboardType: keyboardType,
        maxLines: maxLines,
        onChanged: onChanged,

        style: TextStyle(fontSize: context.sp(15), fontWeight: FontWeight.w600),

        decoration: InputDecoration(
          hintText: hint,

          hintStyle: TextStyle(
            color: const Color(0xFFB3B3B3),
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

            borderSide: BorderSide(color: const Color(0xFFE5E5E5)),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(18)),

            borderSide: const BorderSide(color: Colors.red, width: 1.4),
          ),
        ),
      ),
    ],
  );
}
