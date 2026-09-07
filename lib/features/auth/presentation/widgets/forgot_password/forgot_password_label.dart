import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget forgotPasswordLabel(BuildContext context, String text) {
  return Text(
    text,
    style: TextStyle(
      fontSize: context.sp(15),
      fontWeight: FontWeight.bold,
      color: context.appTheme.textPrimary,
    ),
  );
}
