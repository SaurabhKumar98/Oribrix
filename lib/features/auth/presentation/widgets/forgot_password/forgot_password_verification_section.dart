import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';

Widget forgotPasswordVerifiedSection(BuildContext context) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(5),
      vertical: context.hp(2.5),
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(16)),
      border: Border.all(color: context.appTheme.border.withValues(alpha: 0.5)),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.black.withValues(alpha: 0.06),
          blurRadius: context.radius(16),
          offset: Offset(0, context.hp(0.8)),
        ),
      ],
    ),
    child: Column(
      children: [
        Container(
          width: context.wp(20),
          height: context.wp(20),
          child: AppLottie(asset: AppLottieAssets.verified),
        ),

        SizedBox(height: context.hp(1)),

        Text(
          'OTP Verified',
          style: TextStyle(
            fontSize: context.sp(17),
            fontWeight: FontWeight.w800,
            color: context.appTheme.textPrimary,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          'Your identity has been verified successfully.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w500,
            color: context.appTheme.textSecondary,
          ),
        ),
      ],
    ),
  );
}
