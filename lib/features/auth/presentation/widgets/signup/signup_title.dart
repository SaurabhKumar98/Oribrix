import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget signUpTitle(BuildContext context, String title) {
  return Text(
    title,
    style: TextStyle(
      fontSize: context.sp(13),
      fontWeight: FontWeight.bold,
      letterSpacing: 0.8,
      color: context.appTheme.black,
    ),
  );
}
