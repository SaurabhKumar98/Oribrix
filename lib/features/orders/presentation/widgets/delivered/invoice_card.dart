import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget invoiceCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(14),
          height: context.wp(14),
          decoration: BoxDecoration(
            color: context.appTheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.description_outlined,
            color: context.appTheme.primary,
            size: context.sp(24),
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
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: context.wp(12),
          height: context.wp(12),
          decoration: BoxDecoration(
            color: context.appTheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.download_rounded,
            color: context.appTheme.white,
            size: context.sp(22),
          ),
        ),
      ],
    ),
  );
}
