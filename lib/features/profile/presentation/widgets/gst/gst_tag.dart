import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget gstTag(BuildContext context, String title) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(3),
      vertical: context.hp(0.8),
    ),

    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(context.radius(30)),
    ),

    child: Text(
      title,
      style: TextStyle(
        fontSize: context.sp(12),
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );
}
