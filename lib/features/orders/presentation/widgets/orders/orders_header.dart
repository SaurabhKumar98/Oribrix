import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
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
                fontSize: context.sp(24),
                fontWeight: FontWeight.w700,
              ),
            ),

            Text(
              'Track active · view delivered',
              style: TextStyle(
                fontSize: context.sp(13),
                color: const Color(0xFF7B7B7B),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
