import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';

Widget discoverheader(BuildContext context) {
  return Row(
    children: [
      AppLogo(),

      SizedBox(width: context.wp(3)),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Browse',
              style: TextStyle(
                fontSize: context.sp(24),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary
              ),
            ),

            Text(
              'Pincode 560066 · in stock',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary
              ),
            ),
          ],
        ),
      ),

      // Stack(
      //   children: [
      //     Icon(Icons.notifications_none_outlined, size: context.sp(28)),

      //     Positioned(right: 0, top: 0, child: _badge(context, '3')),
      //   ],
      // ),

      // SizedBox(width: context.wp(4)),

      // Stack(
      //   children: [
      //     Icon(Icons.shopping_cart_outlined, size: context.sp(28)),

      //     Positioned(right: 0, top: 0, child: _badge(context, '5')),
      //   ],
      // ),
    ],
  );
}
