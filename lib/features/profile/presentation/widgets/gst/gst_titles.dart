import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget sectionTitle(BuildContext context, String title) {
  return Text(
    title,
    style: TextStyle(
      fontSize: context.sp(15),
      fontWeight: FontWeight.bold,
      color: context.appTheme.textPrimary,
    ),
  );
}

Widget fieldTitle(BuildContext context, String title, {bool required = false}) {
  return Row(
    children: [
      Text(
        title,
        style: TextStyle(
          fontSize: context.sp(14),
          fontWeight: FontWeight.bold,
          color: context.appTheme.textPrimary,
        ),
      ),
      if (required)
        Text(
          ' *',
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.bold,
            color: context.appTheme.error,
          ),
        ),
    ],
  );
}
