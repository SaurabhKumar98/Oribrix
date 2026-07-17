import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_profile_model.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_tag.dart';

Widget gstHeaderCard(BuildContext context, GstProfileModel profile) {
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
        Row(
          children: [
            Icon(
              Icons.verified_outlined,
              color: context.appTheme.white,
              size: 18,
            ),

            SizedBox(width: context.wp(1.5)),

            Text(
              'VERIFIED ENTITY',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w700,
                color: context.appTheme.white.withValues(alpha: 0.7),
                letterSpacing: 1,
              ),
            ),
          ],
        ),

        SizedBox(height: context.hp(2)),

        Text(
          profile.companyName,
          style: TextStyle(
            fontSize: context.sp(22),
            fontWeight: FontWeight.w800,
            color: context.appTheme.white,
          ),
        ),

        SizedBox(height: context.hp(0.7)),

        Text(
          profile.gstin,
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w500,
            color: context.appTheme.white.withValues(alpha: 0.7),
          ),
        ),

        SizedBox(height: context.hp(2)),

        Row(
          children: [
            gstTag(context, 'Karnataka · 29'),

            SizedBox(width: context.wp(2)),

            gstTag(context, 'Regular'),
          ],
        ),
      ],
    ),
  );
}
