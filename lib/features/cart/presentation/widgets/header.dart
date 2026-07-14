import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';

Widget header(BuildContext context) {
  return Row(
    children: [
      AppLogo(),

      SizedBox(width: context.wp(3)),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Cart',
              style: TextStyle(
                fontSize: context.sp(24),
                fontWeight: FontWeight.w700,
                color: context.appTheme.black,
              ),
            ),

            Text(
              '3 items · 2 sites',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
