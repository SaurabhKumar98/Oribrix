import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';

Widget referStatCard(
  BuildContext context, {
  required String title,
  required String subtitle,
}) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: context.hp(2.2)),

    decoration: BoxDecoration(
      color: Colors.white,

      borderRadius: BorderRadius.circular(context.radius(24)),

      border: Border.all(color: Colors.grey.shade300),
    ),

    child: Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1D1D1D),
          ),
        ),

        SizedBox(height: context.hp(0.5)),

        Text(
          subtitle,
          style: TextStyle(
            fontSize: context.sp(14),
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7C7C7C),
          ),
        ),
      ],
    ),
  );
}
