import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget discoverFilterChip(
  BuildContext context, {
  required String title,
  required bool selected,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(0.25),
    ),
    decoration: BoxDecoration(
      color: selected ? context.appTheme.primary : context.appTheme.background,
      borderRadius: BorderRadius.circular(context.radius(10)),
      // border: Border.all(color: context.appTheme.border),
    ),
    child: Center(
      child: Text(
        title,
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w600,
          color: selected ? context.appTheme.white : context.appTheme.black,
        ),
      ),
    ),
  );
}
