import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget reorderBanner(BuildContext context) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.primaryContainer,
      borderRadius: BorderRadius.circular(context.radius(24)),
      border: Border.all(
        color: context.appTheme.primary.withValues(alpha: 0.25),
      ),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(12),
          height: context.wp(12),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.refresh_rounded,
            color: context.appTheme.primary,
            size: context.sp(22),
          ),
        ),
        SizedBox(width: context.wp(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Reorder in 1 tap",
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(0.3)),
              Text(
                "Pick any past order and we'll refill your cart instantly.",
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
