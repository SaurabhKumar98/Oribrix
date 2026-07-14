import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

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
          color: context.appTheme.textSecondary,
        ),
      ),

      const Spacer(),

      Text(
        value,
        style: TextStyle(
          fontSize: context.sp(17),
          fontWeight: FontWeight.w700,
          color: context.appTheme.textPrimary,
        ),
      ),
    ],
  );
}
