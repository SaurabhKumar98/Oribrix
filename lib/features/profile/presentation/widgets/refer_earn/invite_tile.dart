import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

Widget inviteTile(BuildContext context, RelatedInvitedPerson invite) {
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(2),
    ),

    child: Row(
      children: [
        CircleAvatar(
          radius: context.wp(6.5),
          backgroundColor: context.appTheme.background,
          child: ClipOval(
            child: SizedBox(
              width: context.wp(13),
              height: context.wp(13),
              child: AppCachedImage(
                imageUrl: invite.photo,
                errorWidget: Icon(
                  Icons.person,
                  color: context.appTheme.textSecondary,
                ),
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
                invite.fullName,
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),

        Text(
          invite.amount == 0 ? "---" : "₹ ${invite.amount}",
          style: TextStyle(
            fontSize: context.sp(17),
            fontWeight: FontWeight.w600,
            color: invite.amount == 0
                ? context.appTheme.textSecondary
                : context.appTheme.success,
          ),
        ),
      ],
    ),
  );
}
