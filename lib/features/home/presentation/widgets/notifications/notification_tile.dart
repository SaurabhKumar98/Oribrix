import 'package:flutter/material.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

Widget notificationTile(BuildContext context, NotificationModel item) {
  return Container(
    margin: EdgeInsets.only(bottom: context.hp(1.5)),

    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(context.radius(24)),

      border: Border.all(
        color: item.isUnread
            ? const Color(0xFF8DD8FF)
            : const Color(0xFFE8E8E8),
      ),

      boxShadow: [
        item.isUnread
            ? BoxShadow()
            : BoxShadow(
                offset: Offset(0, 4),
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 10,
              ),
      ],
    ),

    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: context.wp(14),
          height: context.wp(14),

          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: item.iconColor,
          ),

          child: Icon(item.icon, color: Colors.white, size: context.sp(24)),
        ),

        SizedBox(width: context.wp(3.5)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1D1D1D),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(0.4)),

              Text(
                item.subtitle,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF777777),
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: context.wp(2)),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (item.isUnread)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF12A8F5),
                  shape: BoxShape.circle,
                ),
              ),
            SizedBox(height: context.hp(1)),
            Text(
              item.time,
              style: TextStyle(
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w600,
                color: const Color(0xFFA0A0A0),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
