import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/invite_user_model.dart';

Widget inviteTile(BuildContext context, InviteUserModel invite) {
  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(2),
    ),

    child: Row(
      children: [
        CircleAvatar(
          radius: context.wp(6.5),

          backgroundColor: invite.avatarColor,

          child: Text(
            invite.initials,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                invite.name,
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1D1D1D),
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                invite.subtitle,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7C7C7C),
                ),
              ),
            ],
          ),
        ),

        Text(
          invite.reward,
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: invite.reward == '₹0' ? Colors.grey : Colors.green,
          ),
        ),
      ],
    ),
  );
}
