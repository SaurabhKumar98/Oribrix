import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

Widget notificationTile(BuildContext context, NotificationModel item) {
  return Container(
    margin: EdgeInsets.only(bottom: context.hp(1.5)),

    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: context.appTheme.white,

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
                color: context.appTheme.primary.withValues(alpha: 0.3),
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

          child: Icon(item.icon, color: context.appTheme.white, size: context.sp(24)),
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
                        color: context.appTheme.textPrimary,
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
                  color: context.appTheme.textSecondary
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
                decoration:  BoxDecoration(
                  color: context.appTheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            SizedBox(height: context.hp(1)),
            Text(
              item.time,
              style: TextStyle(
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textSecondary
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
