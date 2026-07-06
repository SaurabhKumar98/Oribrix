import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget recentChip(BuildContext context, String title) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(4),
      vertical: context.hp(0.9),
    ),

    decoration: BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(context.radius(40)),

      border: Border.all(color: const Color(0xFFE4E4E4)),
    ),

    child: Text(
      title,

      style: TextStyle(
        fontSize: context.sp(14),
        fontWeight: FontWeight.w600,
        color: const Color(0xFF444444),
      ),
    ),
  );
}
