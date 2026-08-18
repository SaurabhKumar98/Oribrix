import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget homeHeader(
  BuildContext context, {
  required String address,
  String notificationCount = '0',
}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(3),
      vertical: context.hp(1.3),
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.wp(5)),
      border: Border.all(
        color: context.appTheme.border.withValues(alpha: 0.55),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.primary.withValues(alpha: 0.1),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      children: [
        SizedBox(height: context.hp(2)),
        Row(
          children: [
            Container(
              width: context.wp(13),
              height: context.wp(13),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Container(
                margin: EdgeInsets.all(context.wp(2)),
                decoration: BoxDecoration(
                  color: context.appTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  size: context.sp(21),
                  color: context.appTheme.white,
                ),
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Delivering to',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w500,
                          color: context.appTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(16),
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            letterSpacing: -0.2,
                            color: context.appTheme.black.withValues(
                              alpha: 0.92,
                            ),
                          ),
                        ),
                      ),

                      // SizedBox(width: context.wp(1)),

                      // Icon(
                      //   Icons.keyboard_arrow_down_rounded,
                      //   size: context.sp(20),
                      //   color: context.appTheme.textSecondary,
                      // ),
                    ],
                  ),

                  SizedBox(height: context.hp(0.4)),
                ],
              ),
            ),

            SizedBox(width: context.wp(2.5)),

            _topIcon(
              context,
              icon: Icons.notifications_none_rounded,
              count: notificationCount,
            ),
          ],
        ),
      ],
    ),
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
    borderRadius: BorderRadius.circular(context.wp(7)),
    child: Container(
      width: context.wp(13.5),
      height: context.wp(13.5),
      padding: EdgeInsets.all(context.wp(0.8)),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.appTheme.primary.withValues(alpha: 0.08),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appTheme.white,
          border: Border.all(
            color: context.appTheme.primary.withValues(alpha: 0.12),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: context.appTheme.primary.withValues(alpha: 0.14),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: context.appTheme.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: context.wp(8),
              height: context.wp(8),
              // decoration: BoxDecoration(
              //   shape: BoxShape.circle,
              //   color: context.appTheme.primary.withValues(alpha: 0.08),
              // ),
              child: Icon(
                icon,
                size: context.sp(23),
                color: context.appTheme.primary,
              ),
            ),

            if (count != '0')
              Positioned(
                right: -context.wp(1),
                top: -context.wp(1),
                child: Container(
                  constraints: BoxConstraints(
                    minWidth: context.wp(5.2),
                    minHeight: context.wp(5.2),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: context.wp(1.2)),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary,
                    borderRadius: BorderRadius.circular(context.wp(3)),
                    border: Border.all(color: context.appTheme.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: context.appTheme.primary.withValues(alpha: 0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: context.sp(8.5),
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
