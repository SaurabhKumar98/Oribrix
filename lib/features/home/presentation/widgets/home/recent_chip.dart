import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget recentChip(BuildContext context, String title) {
  final theme = context.appTheme;

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(3.5),
      vertical: context.hp(0.9),
    ),
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(30)),
      border: Border.all(color: theme.border, width: 0.8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.history_rounded,
          size: context.sp(15),
          color: theme.textSecondary,
        ),
        SizedBox(width: context.wp(1.8)),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}