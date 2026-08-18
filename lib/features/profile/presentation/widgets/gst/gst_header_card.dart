import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_tag.dart';

Widget gstHeaderCard(BuildContext context, GSTData profile) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(5)),

    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(32)),

      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF5EA8FF), Color(0xFF8D1F33)],
      ),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(3),
            vertical: context.hp(0.8),
          ),

          decoration: BoxDecoration(
            color: context.appTheme.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(context.radius(20)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                profile.isVerified ? Icons.verified_outlined : Icons.pending,
                color: profile.isVerified
                    ? context.appTheme.success
                    : context.appTheme.warning,
                size: 18,
              ),

              SizedBox(width: context.wp(1.5)),

              Text(
                profile.isVerified ? 'VERIFIED' : 'UNDER REVIEW',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w700,
                  color: profile.isVerified
                      ? context.appTheme.success
                      : context.appTheme.warning,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: context.hp(1)),

        Text(
          profile.legalName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: context.sp(22),
            fontWeight: FontWeight.bold,
            color: context.appTheme.white,
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          profile.gstin,
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w500,
            color: context.appTheme.white.withValues(alpha: 0.7),
          ),
        ),

        SizedBox(height: context.hp(1)),

        Row(children: [gstTag(context, profile.billingState)]),
      ],
    ),
  );
}
