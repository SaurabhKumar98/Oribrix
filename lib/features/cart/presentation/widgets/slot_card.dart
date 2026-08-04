import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget slotCard(
  BuildContext context, {
  required String title,
  required String subtitle,
  bool selected = false,
}) {
  return Container(
    height: context.hp(10),
    padding: EdgeInsets.all(context.radius(2)),
    decoration: BoxDecoration(
      color: selected
          ? context.appTheme.primary
          : context.appTheme.border.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(context.radius(24)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w700,
            color: selected
                ? context.appTheme.white
                : context.appTheme.textSecondary,
          ),
        ),

        if (subtitle.isNotEmpty) ...[
          SizedBox(height: context.hp(0.4)),

          Text(
            subtitle,
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w700,
              color: selected
                  ? context.appTheme.white
                  : context.appTheme.textSecondary,
            ),
          ),
        ],
      ],
    ),
  );
}
