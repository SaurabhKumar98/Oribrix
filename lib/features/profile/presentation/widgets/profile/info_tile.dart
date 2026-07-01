import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget infoTile(
  BuildContext context, {
  required IconData icon,
  required String title,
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
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(40)),
      border: Border.all(color: const Color(0xFFE9E9E9)),
    ),
    child: Row(
      children: [
        Icon(icon, size: context.sp(22), color: const Color(0xFF7D7D7D)),

        SizedBox(width: context.wp(4)),

        Text(
          title,
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF5F5F5F),
          ),
        ),

        const Spacer(),

        Text(
          value,
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    ),
  );
}
