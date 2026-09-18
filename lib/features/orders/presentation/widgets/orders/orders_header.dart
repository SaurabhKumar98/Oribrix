import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';

Widget ordersHeader(BuildContext context) {
  return Row(
    children: [
      AppLogo(),

      SizedBox(width: context.wp(3)),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Orders',
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              'Track active · view delivered',
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),

      InkWell(
        onTap: () {
          context.push(AppRoutes.reorderHistory);
        },
        child: Container(
          width: context.wp(12),
          height: context.wp(12),
          decoration: BoxDecoration(
            color: context.appTheme.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: context.appTheme.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.refresh_rounded,
            color: context.appTheme.white,
            size: context.sp(25),
          ),
        ),
      ),

      SizedBox(height: context.hp(1.5)),
    ],
  );
}
