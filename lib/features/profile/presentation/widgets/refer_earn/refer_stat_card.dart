import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget referStatCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: context.hp(2.2)),

    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(24)),

      border: Border.all(color: context.appTheme.border),
    ),

    child: Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: context.appTheme.textPrimary,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          subtitle,
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary,
          ),
        ),
      ],
    ),
  );
}
