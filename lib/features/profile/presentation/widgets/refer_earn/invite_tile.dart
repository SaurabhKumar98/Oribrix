import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

Widget inviteTile(BuildContext context, RelatedInvitedPerson p) {
  final done = p.hasPlacedFirstOrder;
  final color = done ? const Color(0xFF16A34A) : const Color(0xFFF59E0B);

  return Padding(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(3.5),
      vertical: context.hp(1.4),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: context.radius(22),
          backgroundColor: Colors.grey.shade200,
          backgroundImage: p.photo.isNotEmpty ? NetworkImage(p.photo) : null,
          child: p.photo.isEmpty
              ? Text(
                  p.fullName.isNotEmpty ? p.fullName[0].toUpperCase() : '?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: context.sp(16),
                    color: context.appTheme.black,
                  ),
                )
              : null,
        ),
        SizedBox(width: context.wp(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.black,
                ),
              ),
              SizedBox(height: context.hp(0.3)),
              Text(
                'Joined ${formatDate(p.joinedAt)}',
                style: TextStyle(
                  fontSize: context.sp(11.5),
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              done ? '+₹${p.amount}' : 'Pending',
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            SizedBox(height: context.hp(0.3)),
            Text(
              done ? 'First order placed' : 'Awaiting first order',
              style: TextStyle(
                fontSize: context.sp(10.5),
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}