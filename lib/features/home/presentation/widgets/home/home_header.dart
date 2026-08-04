import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';

Widget homeHeader(
  BuildContext context, {
  required String address,
  String notificationCount = '0',
}) {
  return Row(
    children: [
      const AppLogo(),

      SizedBox(width: context.wp(3)),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivering to',
              style: TextStyle(
                fontSize: context.sp(13.5),
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(0.3)),

            Text(
              address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: context.appTheme.black.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),

      _topIcon(
        context,
        icon: Icons.notifications_none_rounded,
        count: notificationCount,
      ),
    ],
  );
}

Widget _topIcon(
  BuildContext context, {
  required IconData icon,
  required String count,
}) {
  return InkWell(
    onTap: () {
      context.push(AppRoutes.notifications);
    },
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(context.wp(2)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            shape: BoxShape.circle,
            border: Border.all(color: context.appTheme.border, width: 1),
          ),
          child: Icon(
            icon,
            size: context.sp(28),
            color: context.appTheme.textPrimary,
          ),
        ),

        Positioned(
          right: -5,
          top: -5,
          child: Container(
            width: context.wp(5),
            height: context.wp(5),
            decoration: BoxDecoration(
              color: context.appTheme.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              count,
              style: TextStyle(
                fontSize: context.sp(9),
                fontWeight: FontWeight.w700,
                color: context.appTheme.white,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
