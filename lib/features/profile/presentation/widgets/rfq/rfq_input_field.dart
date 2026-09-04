import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget rfqInputField(
  BuildContext context, {
  required String title,
  required String hint,
  required Function(String value) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w600,
          color: const Color(0xFF9A9A9A),
          letterSpacing: 1,
        ),
      ),

      SizedBox(height: context.hp(1)),

      TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,

          contentPadding: EdgeInsets.symmetric(
            horizontal: context.wp(5),
            vertical: context.hp(2),
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(40)),
            borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(40)),
            borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(context.radius(40)),
            borderSide: const BorderSide(color: Color(0xFFC92D47)),
          ),
        ),
      ),
    ],
  );
}
