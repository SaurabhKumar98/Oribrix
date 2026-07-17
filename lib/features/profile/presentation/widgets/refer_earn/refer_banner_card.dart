import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_event.dart';

Widget referBannerCard(BuildContext context, ReferralData? data) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(context.wp(6)),

    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(context.radius(32)),

      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,

        colors: [Color(0xFF4DB2FF), Color(0xFFB31639), Color(0xFF3D0012)],
      ),
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Icon(
          Icons.card_giftcard,
          color: context.appTheme.white,
          size: context.sp(34),
        ),

        SizedBox(height: context.hp(2)),

        Text(
          data?.title ?? 'Earn ₹ 500 For Every Contractor you Bring',
          style: TextStyle(
            fontSize: context.sp(22),
            fontWeight: FontWeight.w800,
            color: context.appTheme.white,
            height: 1.2,
          ),
        ),

        SizedBox(height: context.hp(1.5)),

        Text(
          data?.description ??
              'They get ₹250 off their first order. '
                  'You get ₹500 credit once they place it.',
          style: TextStyle(
            fontSize: context.sp(13),
            fontWeight: FontWeight.w500,
            color: context.appTheme.white.withValues(alpha: 0.92),
          ),
        ),

        SizedBox(height: context.hp(2)),

        Container(
          padding: EdgeInsets.all(context.wp(4)),

          decoration: BoxDecoration(
            color: context.appTheme.white.withValues(alpha: 0.12),

            borderRadius: BorderRadius.circular(context.radius(26)),
          ),

          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'YOUR CODE',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w700,
                        color: context.appTheme.white.withValues(alpha: 0.7),
                        letterSpacing: 1,
                      ),
                    ),

                    Text(
                      data?.myReferralCode ?? '------------',
                      style: TextStyle(
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w800,
                        color: context.appTheme.white,
                      ),
                    ),
                  ],
                ),
              ),

              InkWell(
                borderRadius: BorderRadius.circular(context.radius(40)),

                onTap: () {
                  context.read<ReferEarnBloc>().add(
                    const CopyReferralCodePressed(),
                  );
                },

                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(5),
                    vertical: context.hp(1.2),
                  ),

                  decoration: BoxDecoration(
                    color: context.appTheme.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radius(40)),
                  ),

                  child: Text(
                    'Copy',
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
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
