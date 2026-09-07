import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget referEarnCard(BuildContext context, {required String code}) {
  return Container(
    padding: EdgeInsets.all(context.wp(5)),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(28)),
      color: context.appTheme.black,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Refer & earn ₹500',
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: context.appTheme.white,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          'Both get ₹500 credit on first order',
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.bold,
            color: context.appTheme.white.withValues(alpha: 0.7),
          ),
        ),

        SizedBox(height: context.hp(1)),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.6),
          ),
          decoration: BoxDecoration(
            color: context.appTheme.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(context.radius(40)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  code,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.white,
                  ),
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(5),
                  vertical: context.hp(1),
                ),
                decoration: BoxDecoration(
                  color: context.appTheme.primary,
                  borderRadius: BorderRadius.circular(context.radius(30)),
                ),
                child: Text(
                  'Share',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
