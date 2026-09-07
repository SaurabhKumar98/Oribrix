import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

Widget infoTile(
  BuildContext context, {
  required IconData icon,
  required String value,
  Color valueColor = const Color(0xFF1D1D1D),
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(2),
    ),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Row(
      children: [
        Icon(icon, size: context.sp(22), color: context.appTheme.textSecondary),

        SizedBox(width: context.wp(3)),

        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    ),
  );
}
