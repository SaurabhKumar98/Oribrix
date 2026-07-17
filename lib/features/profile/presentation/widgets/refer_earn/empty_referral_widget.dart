import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class EmptyReferralWidget extends StatelessWidget {
  const EmptyReferralWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(6),
        vertical: context.hp(4),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(28)),
        border: Border.all(color: context.appTheme.primary.withValues(alpha: .15)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: context.wp(10),
            backgroundColor: context.appTheme.primary.withValues(alpha: .08),
            child: Icon(
              Icons.group_add_rounded,
              color: context.appTheme.primary,
              size: context.sp(38),
            ),
          ),

          SizedBox(height: context.hp(2)),

          Text(
            "No Referrals Yet",
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: context.hp(.8)),

          Text(
            "Invite your friends using your referral code.\nOnce they sign up, they'll appear here.",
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
}
