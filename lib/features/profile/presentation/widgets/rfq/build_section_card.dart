import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget buildSectionCard(
  BuildContext context, {
  bool isRequired = false,
  required IconData icon,
  required String title,
  required Widget child,
}) {
  return Container(
    width: double.infinity,

    padding: EdgeInsets.all(context.wp(4)),

    decoration: BoxDecoration(
      color: context.appTheme.white,

      borderRadius: BorderRadius.circular(context.radius(20)),

      border: Border.all(color: context.appTheme.border),

      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Container(
              height: context.wp(10),
              width: context.wp(10),

              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),

                borderRadius: BorderRadius.circular(context.radius(12)),
              ),

              child: Icon(
                icon,
                color: context.appTheme.primary,
                size: context.sp(21),
              ),
            ),

            SizedBox(width: context.wp(3)),

            Text(
              title,
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.bold,
                color: context.appTheme.textPrimary,
              ),
            ),
            SizedBox(width: context.wp(2)),
            isRequired ? Text("*",style:TextStyle(
              color: context.appTheme.error
            ),) : SizedBox(),
          ],
        ),

        SizedBox(height: context.hp(2)),

        child,
      ],
    ),
  );
}
