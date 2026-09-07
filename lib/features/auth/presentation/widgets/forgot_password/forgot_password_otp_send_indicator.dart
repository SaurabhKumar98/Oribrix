import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';

Widget forgotPasswordOtpSentIndicator(BuildContext context, String identifier) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(1.8),
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(12)),
      boxShadow: [
        BoxShadow(
          offset: const Offset(0, 4),
          color: context.appTheme.border.withValues(alpha: 0.5),
          blurRadius: 10,
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,

      children: [
        Container(
          width: context.wp(10),
          height: context.wp(10),
          decoration: BoxDecoration(
            color: context.appTheme.success.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: AppLottie(asset: AppLottieAssets.verified),
        ),

        SizedBox(width: context.wp(3)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'OTP sent successfully to',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.textPrimary,
                ),
              ),

              SizedBox(height: context.hp(0.2)),

              Text(
                identifier,
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.success,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
