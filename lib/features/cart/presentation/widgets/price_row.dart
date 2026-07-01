import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget priceRow(
  BuildContext context,
  String title,
  String value, {
  bool isBold = false,
}) {
  return Row(
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(15),
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          color: const Color(0xFF4A4A4A),
        ),
      ),

      const Spacer(),

      Text(
        value,
        style: TextStyle(
          fontSize: context.sp(17),
          fontWeight: FontWeight.w700,
          color: const Color(0xFF1D1D1D),
        ),
      ),
    ],
  );
}
