import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget referEarnCard(BuildContext context, {required String code}) {
  return Container(
    padding: EdgeInsets.all(context.wp(5)),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(28)),
      color: const Color(0xFF121212),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Refer & earn ₹500',
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          'Both get ₹500 credit on first order',
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.bold,
            color: Colors.white70,
          ),
        ),

        SizedBox(height: context.hp(1)),

        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.6),
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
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
                    color: Colors.white,
                  ),
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(5),
                  vertical: context.hp(1),
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(context.radius(30)),
                ),
                child: Text(
                  'Share',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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
