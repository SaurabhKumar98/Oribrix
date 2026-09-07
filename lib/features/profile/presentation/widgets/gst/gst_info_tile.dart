import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget gstInfoTile(
  BuildContext context, {
  required String title,
  required String value,
  bool isLast = false,
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(5),
      vertical: context.hp(2.2),
    ),

    decoration: BoxDecoration(
      border: isLast
          ? null
          : Border(
              bottom: BorderSide(color: context.appTheme.border, width: 0.5),
            ),
    ),

    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.wp(26),

          child: Text(
            title,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w500,
              color: context.appTheme.textSecondary,
            ),
          ),
        ),

        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textPrimary.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    ),
  );
}
