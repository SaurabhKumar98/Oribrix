import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_logo.dart';

Widget header(BuildContext context, bool isTrue) {
  return Row(
    children: [
      isTrue
          ? AppBackButton(
              onTap: () {
                context.pop(true);
              },
            )
          : AppLogo(),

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
          ],
        ),
      ),
    ],
  );
}
