import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget deliveredStatusCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(5)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      border: Border.all(
        color: context.appTheme.border.withValues(alpha: 0.6),
        width: 0.8,
      ),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.primary.withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(15),
          height: context.wp(15),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.10),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: context.wp(10),
              height: context.wp(10),
              decoration: BoxDecoration(
                color: context.appTheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                color: context.appTheme.white,
                size: context.sp(22),
              ),
            ),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(height: context.hp(0.1)),

              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w800,
                  color: context.appTheme.textPrimary,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
