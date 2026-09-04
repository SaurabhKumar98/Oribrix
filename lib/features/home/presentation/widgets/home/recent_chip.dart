import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget recentChip(BuildContext context, String title) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(0.9),
    ),

    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(20)),

      border: Border.all(color: context.appTheme.border),
    ),

    child: Text(
      title,

      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.w600,
        color: context.appTheme.textSecondary,
      ),
    ),
  );
}
