import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget sectionTitle(
  BuildContext context,
  String title, {
  required bool required,
}) {
  return Row(
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(14),

          fontWeight: FontWeight.w700,

          color: context.appTheme.textPrimary,
        ),
      ),
      if (required)
        Text(
          ' *',
          style: TextStyle(
            color: context.appTheme.error,
            fontWeight: FontWeight.w700,
          ),
        ),
    ],
  );
}
